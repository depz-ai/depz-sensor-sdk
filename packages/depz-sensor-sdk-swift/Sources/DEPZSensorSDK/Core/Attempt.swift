/// Runs `cleanup` after `body` in any case. The error of `body` comes first, then the one of `cleanup`.
func attempt<R>(_ body: () throws -> R, finally cleanup: () throws -> Void) throws -> R {
    let result: R
    do { result = try body() } catch {
        try? cleanup()
        throw error
    }
    try cleanup()
    return result
}
