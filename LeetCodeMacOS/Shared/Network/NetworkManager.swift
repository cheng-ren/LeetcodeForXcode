//
//  NetworkManager.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// 网络请求管理器
class NetworkManager {
    static let shared = NetworkManager()

    private let session: URLSession
    private let baseURL = "https://leetcode.cn"

    private init() {
        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        config.httpCookieStorage = HTTPCookieStorage.shared
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        self.session = URLSession(configuration: config)
    }

    // MARK: - Request Methods

    func request<T: Decodable>(
        path: String,
        method: HTTPMethod = .get,
        parameters: [String: Any]? = nil,
        headers: [String: String]? = nil
    ) async throws -> T {
        let url = URL(string: baseURL + path)!
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue

        // 添加通用请求头
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(baseURL, forHTTPHeaderField: "Origin")
        request.setValue(baseURL, forHTTPHeaderField: "Referer")
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")

        // 添加自定义请求头
        headers?.forEach { request.setValue($1, forHTTPHeaderField: $0) }

        // 添加 CSRF Token
        if let credentials = CredentialsManager.shared.credentials {
            request.setValue(credentials.csrfToken, forHTTPHeaderField: "x-csrftoken")
        }

        // 添加请求体
        if let parameters = parameters {
            request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        }

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.httpError(httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            decoder.dateDecodingStrategy = .secondsSince1970
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingError(error)
        }
    }

    func graphQL<T: Decodable>(
        query: String,
        variables: [String: Any]? = nil,
        operationName: String? = nil
    ) async throws -> T {
        var body: [String: Any] = ["query": query]
        if let variables = variables {
            body["variables"] = variables
        }
        if let operationName = operationName {
            body["operationName"] = operationName
        }

        return try await request(
            path: "/graphql/",
            method: .post,
            parameters: body
        )
    }
}

// MARK: - Supporting Types

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

enum NetworkError: LocalizedError {
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case unauthorized
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "无效的响应"
        case .httpError(let code):
            return "HTTP 错误: \(code)"
        case .decodingError(let error):
            return "数据解析错误: \(error.localizedDescription)"
        case .unauthorized:
            return "未授权，请重新登录"
        case .unknown(let error):
            return "未知错误: \(error.localizedDescription)"
        }
    }
}

