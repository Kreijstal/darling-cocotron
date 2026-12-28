@preconcurrency import Foundation
@_exported import CoreData

private func _executeFetch(_ ctx: NSManagedObjectContext, _ request: AnyObject) throws -> [Any] {
    typealias FetchIMP = @convention(c) (AnyObject, Selector, AnyObject, UnsafeMutablePointer<NSError?>) -> NSArray?
    let sel = Selector(("executeFetchRequest:error:"))
    guard let imp = ctx.method(for: sel) else { return [] }
    let fn = unsafeBitCast(imp, to: FetchIMP.self)
    var err: NSError? = nil
    let res = fn(ctx, sel, request, &err)
    if let err = err { throw err }
    return (res as? [Any]) ?? []
}

private func _executeCount(_ ctx: NSManagedObjectContext, _ request: AnyObject) throws -> Int {
    typealias CountIMP = @convention(c) (AnyObject, Selector, AnyObject, UnsafeMutablePointer<NSError?>) -> Int
    let sel = Selector(("countForFetchRequest:error:"))
    guard let imp = ctx.method(for: sel) else { return 0 }
    let fn = unsafeBitCast(imp, to: CountIMP.self)
    var err: NSError? = nil
    let res = fn(ctx, sel, request, &err)
    if let err = err { throw err }
    return res
}

@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension NSManagedObjectContext {
    public func fetch<T: NSFetchRequestResult>(_ request: NSFetchRequest<T>) throws -> [T] {
        return try _executeFetch(self, request) as? [T] ?? []
    }

    @_disfavoredOverload
    public func fetch(_ request: NSFetchRequest<any NSFetchRequestResult>) throws -> [Any] {
        return try _executeFetch(self, request)
    }

    public func count<T: NSFetchRequestResult>(for request: NSFetchRequest<T>) throws -> Int {
        return try _executeCount(self, request)
    }
}

private func _performAndWaitThrowing<T>(_ ctx: NSManagedObjectContext, _ block: () throws -> T) throws -> T {
    var result: Result<T, Error>!
    withoutActuallyEscaping(block) { escaping in
        ctx.performAndWait {
            result = Result { try escaping() }
        }
    }
    return try result.get()
}

private func _performAsyncThrowing<T>(
    _ ctx: NSManagedObjectContext,
    _ schedule: NSManagedObjectContext.ScheduledTaskType,
    _ block: @escaping () throws -> T
) async throws -> T {
    _ = schedule
    return try await withCheckedThrowingContinuation { cont in
        ctx.perform {
            do {
                cont.resume(returning: try block())
            } catch {
                cont.resume(throwing: error)
            }
        }
    }
}

@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension NSManagedObjectContext {
    public enum ScheduledTaskType: Equatable, Hashable, Sendable {
        case immediate
        case enqueued
    }

    public func performAndWait<T>(_ block: () throws -> T) throws -> T {
        return try _performAndWaitThrowing(self, block)
    }

    public func perform<T>(
        schedule: ScheduledTaskType = .immediate,
        _ block: @escaping () throws -> T
    ) async throws -> T {
        return try await _performAsyncThrowing(self, schedule, block)
    }
}
