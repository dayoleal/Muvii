//
//  StubURLProtocol.swift
//  MovieCatalogTests
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation

/// A `URLProtocol` that answers every request from a closure, so tests never touch the network.
///
/// The handler is global, so suites that use it are marked `.serialized`.
final class StubURLProtocol: URLProtocol {
    typealias Handler = (URLRequest) throws -> (statusCode: Int, data: Data)

    private static let lock = NSLock()
    nonisolated(unsafe) private static var handler: Handler?
    nonisolated(unsafe) private static var recorded: [URLRequest] = []

    /// Sets the handler and forgets the requests recorded so far.
    static func install(_ handler: @escaping Handler) {
        lock.withLock {
            self.handler = handler
            recorded = []
        }
    }

    /// Every request received since ``install(_:)``, in order.
    static var requests: [URLRequest] {
        lock.withLock { recorded }
    }

    /// A session whose only protocol is this stub.
    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let handler = Self.lock.withLock { () -> Handler? in
            Self.recorded.append(request)
            return Self.handler
        }

        do {
            guard let handler else { throw URLError(.badServerResponse) }
            let (statusCode, data) = try handler(request)
            let response = HTTPURLResponse(
                url: request.url ?? URL(fileURLWithPath: "/"),
                statusCode: statusCode,
                httpVersion: "HTTP/1.1",
                headerFields: ["Content-Type": "application/json"]
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

extension URLRequest {
    /// The URL path, for example `/3/movie/popular`.
    var path: String { url?.path ?? "" }

    /// The query items by name.
    var query: [String: String] {
        let items = url.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false)?.queryItems } ?? []
        return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
    }
}
