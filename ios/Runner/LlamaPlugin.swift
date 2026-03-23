import Flutter
import UIKit

// MARK: - LlamaPlugin
// Bridges Flutter MethodChannel → llama.cpp C API via a thin ObjC-Swift wrapper.
// llama.cpp must be added as a Swift Package or via CocoaPods (see Podfile).

@objc class LlamaPlugin: NSObject, FlutterPlugin {

    private var model: OpaquePointer?  // llama_model*
    private var ctx:   OpaquePointer?  // llama_context*
    private let queue = DispatchQueue(label: "com.aihub.llama", qos: .userInitiated)

    // MARK: Registration
    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "ai_hub/llama",
            binaryMessenger: registrar.messenger()
        )
        let instance = LlamaPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    // MARK: Method handler
    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any] ?? [:]

        switch call.method {

        case "loadModel":
            guard let modelPath = args["modelPath"] as? String else {
                return result(FlutterError(code: "ARG", message: "modelPath required", details: nil))
            }
            let nThreads = args["nThreads"] as? Int32 ?? 4
            let nCtx     = args["nCtx"]     as? UInt32 ?? 512

            queue.async {
                do {
                    try self.loadModel(path: modelPath, nThreads: nThreads, nCtx: nCtx)
                    DispatchQueue.main.async { result(true) }
                } catch {
                    DispatchQueue.main.async {
                        result(FlutterError(code: "LOAD_ERR", message: error.localizedDescription, details: nil))
                    }
                }
            }

        case "infer":
            guard let prompt = args["prompt"] as? String else {
                return result(FlutterError(code: "ARG", message: "prompt required", details: nil))
            }
            let maxTokens   = args["maxTokens"]   as? Int32 ?? 256
            let temperature = args["temperature"]  as? Float ?? 0.7

            guard ctx != nil else {
                return result(FlutterError(code: "NOT_LOADED", message: "Model not loaded", details: nil))
            }

            queue.async {
                let output = self.infer(prompt: prompt, maxTokens: maxTokens, temperature: temperature)
                DispatchQueue.main.async { result(output) }
            }

        case "unloadModel":
            queue.async {
                self.unload()
                DispatchQueue.main.async { result(nil) }
            }

        case "getFreeMemoryMB":
            let free = ProcessInfo.processInfo.physicalMemory / 1024 / 1024
            // Approximate: report half as "usable free" (conservative)
            result(Int(free / 2))

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - llama.cpp wrappers

    private func loadModel(path: String, nThreads: Int32, nCtx: UInt32) throws {
        // Free existing
        unload()

        var mparams = llama_model_default_params()
        mparams.n_gpu_layers = 0 // CPU only on most iOS devices

        guard let m = llama_load_model_from_file(path, mparams) else {
            throw NSError(domain: "LlamaPlugin", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Failed to load model at \(path)"])
        }
        model = m

        var cparams = llama_context_default_params()
        cparams.n_ctx            = nCtx
        cparams.n_threads        = nThreads
        cparams.n_threads_batch  = nThreads

        guard let c = llama_new_context_with_model(m, cparams) else {
            llama_free_model(m)
            model = nil
            throw NSError(domain: "LlamaPlugin", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "Failed to create llama context"])
        }
        ctx = c
    }

    private func infer(prompt: String, maxTokens: Int32, temperature: Float) -> String {
        guard let ctx = ctx, let model = model else { return "[Error: model not loaded]" }

        // Tokenize
        var tokens = [llama_token](repeating: 0, count: prompt.utf8.count + 8)
        let nTokens = llama_tokenize(
            model, prompt, Int32(prompt.utf8.count),
            &tokens, Int32(tokens.count),
            true, false
        )
        guard nTokens > 0 else { return "[Error: tokenization failed]" }
        tokens = Array(tokens.prefix(Int(nTokens)))

        // Decode prompt
        llama_kv_cache_clear(ctx)
        var batch = llama_batch_get_one(&tokens, nTokens)
        guard llama_decode(ctx, batch) == 0 else { return "[Error: decode failed]" }

        // Sampler chain
        var sparams = llama_sampler_chain_default_params()
        let sampler = llama_sampler_chain_init(sparams)
        llama_sampler_chain_add(sampler, llama_sampler_init_temp(temperature))
        llama_sampler_chain_add(sampler, llama_sampler_init_dist(UInt32(LLAMA_DEFAULT_SEED)))
        defer { llama_sampler_free(sampler) }

        // Generate
        var output = ""
        var tok: llama_token = 0
        for _ in 0..<maxTokens {
            tok = llama_sampler_sample(sampler, ctx, -1)
            if llama_token_is_eog(model, tok) { break }

            var buf = [CChar](repeating: 0, count: 256)
            let n = llama_token_to_piece(model, tok, &buf, Int32(buf.count), 0, false)
            if n > 0 {
                output += String(bytes: buf.prefix(Int(n)).map { UInt8(bitPattern: $0) }, encoding: .utf8) ?? ""
            }

            var nextTok = tok
            var nextBatch = llama_batch_get_one(&nextTok, 1)
            if llama_decode(ctx, nextBatch) != 0 { break }
        }

        return output
    }

    private func unload() {
        if let c = ctx { llama_free(c); ctx = nil }
        if let m = model { llama_free_model(m); model = nil }
    }
}
