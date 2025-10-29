//
//  LeetCodeAPI.swift
//  LeetCodeSwift
//
//  Created by AI Assistant on 2025/10/28.
//

import Foundation

/// LeetCode API 接口
class LeetCodeAPI {
    static let shared = LeetCodeAPI()
    private let network = NetworkManager.shared

    // MARK: - 认证相关

    /// 登录
    func login(username: String, password: String) async throws -> LoginCredentials {
        // 1. 获取 CSRF Token
        let csrfToken = try await getCsrfToken()

        // 2. 执行登录
        let loginParams: [String: Any] = [
            "login": username,
            "password": password
        ]

        let headers = [
            "x-csrftoken": csrfToken,
            "referer": "https://leetcode.cn/accounts/login/"
        ]

        struct LoginResponse: Codable {
            let error: String?
        }

        let response: LoginResponse = try await network.request(
            path: "/accounts/login/",
            method: .post,
            parameters: loginParams,
            headers: headers
        )

        if let error = response.error, !error.isEmpty {
            throw NetworkError.unknown(NSError(domain: "Login", code: -1, userInfo: [NSLocalizedDescriptionKey: error]))
        }

        // 3. 获取 Session
        let sessionId = try await getSessionId()

        let credentials = LoginCredentials(
            csrfToken: csrfToken,
            sessionId: sessionId,
            username: username
        )

        CredentialsManager.shared.credentials = credentials
        return credentials
    }

    /// 获取用户信息
    func getUserInfo() async throws -> User {
        struct Response: Codable {
            struct Data: Codable {
                let userStatus: UserStatus

                struct UserStatus: Codable {
                    let username: String
                    let realName: String?
                    let avatar: String?
                    let userSlug: String
                }
            }
            let data: Data
        }

        let query = """
        query globalData {
            userStatus {
                username
                realName
                avatar
                userSlug
            }
        }
        """

        let response: Response = try await network.graphQL(query: query)
        let status = response.data.userStatus

        return User(
            username: status.username,
            realName: status.realName,
            avatar: status.avatar,
            userSlug: status.userSlug
        )
    }

    /// 获取用户统计
    func getUserStats() async throws -> UserStats {
        struct Response: Codable {
            struct Data: Codable {
                let userProfileUserQuestionProgress: UserStats
            }
            let data: Data
        }

        let query = """
        query userQuestionProgress($userSlug: String!) {
            userProfileUserQuestionProgress(userSlug: $userSlug) {
                numAcceptedQuestions {
                    difficulty
                    count
                }
                numFailedQuestions {
                    difficulty
                    count
                }
                numUntouchedQuestions {
                    difficulty
                    count
                }
            }
        }
        """

        guard let user = try? await getUserInfo() else {
            throw NetworkError.unauthorized
        }

        let variables = ["userSlug": user.userSlug]
        let response: Response = try await network.graphQL(query: query, variables: variables)

        return response.data.userProfileUserQuestionProgress
    }

    // MARK: - 题目相关

    /// 获取题目列表
    func getProblems(
        limit: Int = 50,
        skip: Int = 0,
        filters: [String: Any]? = nil
    ) async throws -> [Problem] {
        struct Response: Codable {
            struct Data: Codable {
                let problemsetQuestionList: QuestionList

                struct QuestionList: Codable {
                    let total: Int
                    let questions: [QuestionNode]
                }

                struct QuestionNode: Codable {
                    let questionId: String
                    let questionFrontendId: String
                    let title: String
                    let titleCn: String
                    let titleSlug: String
                    let difficulty: String
                    let isPaidOnly: Bool
                    let topicTags: [TagNode]
                    let status: String?
                    let acRate: Double

                    struct TagNode: Codable {
                        let name: String
                        let nameTranslated: String
                        let slug: String
                    }
                }
            }
            let data: Data
        }

        let query = """
        query problemsetQuestionList($categorySlug: String, $limit: Int, $skip: Int, $filters: ProblemFilters) {
            problemsetQuestionList(
                categorySlug: $categorySlug
                limit: $limit
                skip: $skip
                filters: $filters
            ) {
                total
                questions {
                    questionId
                    questionFrontendId
                    title
                    titleCn
                    titleSlug
                    difficulty
                    isPaidOnly
                    topicTags {
                        name
                        nameTranslated
                        slug
                    }
                    status
                    acRate
                }
            }
        }
        """

        var variables: [String: Any] = [
            "categorySlug": "",
            "limit": limit,
            "skip": skip
        ]

        if let filters = filters {
            variables["filters"] = filters
        }

        let response: Response = try await network.graphQL(query: query, variables: variables)

        return response.data.problemsetQuestionList.questions.map { q in
            Problem(
                id: q.questionId,
                questionId: q.questionFrontendId,
                title: q.title,
                titleCn: q.titleCn,
                titleSlug: q.titleSlug,
                difficulty: Problem.Difficulty(rawValue: q.difficulty.uppercased()) ?? .easy,
                isPaidOnly: q.isPaidOnly,
                topicTags: q.topicTags.map { Tag(name: $0.name, nameTranslated: $0.nameTranslated, slug: $0.slug) },
                status: q.status.flatMap { Problem.Status(rawValue: $0) },
                acRate: q.acRate,
                content: nil,
                translatedContent: nil
            )
        }
    }

    /// 获取题目详情
    func getProblemDetail(titleSlug: String) async throws -> ProblemDetail {
        struct Response: Codable {
            struct Data: Codable {
                let question: QuestionDetail

                struct QuestionDetail: Codable {
                    let questionId: String
                    let questionFrontendId: String
                    let title: String
                    let titleCn: String
                    let content: String
                    let translatedContent: String
                    let difficulty: String
                    let topicTags: [TagNode]
                    let codeSnippets: [CodeSnippetNode]
                    let sampleTestCase: String
                    let exampleTestcases: String?

                    struct TagNode: Codable {
                        let name: String
                        let nameTranslated: String
                        let slug: String
                    }

                    struct CodeSnippetNode: Codable {
                        let lang: String
                        let langSlug: String
                        let code: String
                    }
                }
            }
            let data: Data
        }

        let query = """
        query questionData($titleSlug: String!) {
            question(titleSlug: $titleSlug) {
                questionId
                questionFrontendId
                title
                titleCn
                content
                translatedContent
                difficulty
                topicTags {
                    name
                    nameTranslated
                    slug
                }
                codeSnippets {
                    lang
                    langSlug
                    code
                }
                sampleTestCase
                exampleTestcases
            }
        }
        """

        let variables = ["titleSlug": titleSlug]
        let response: Response = try await network.graphQL(query: query, variables: variables)
        let q = response.data.question

        return ProblemDetail(
            questionId: q.questionFrontendId,
            title: q.title,
            titleCn: q.titleCn,
            content: q.content,
            translatedContent: q.translatedContent,
            difficulty: Problem.Difficulty(rawValue: q.difficulty.uppercased()) ?? .easy,
            topicTags: q.topicTags.map { Tag(name: $0.name, nameTranslated: $0.nameTranslated, slug: $0.slug) },
            codeSnippets: q.codeSnippets.map { CodeSnippet(lang: $0.lang, langSlug: $0.langSlug, code: $0.code) },
            sampleTestCase: q.sampleTestCase,
            exampleTestcases: q.exampleTestcases
        )
    }

    /// 获取每日一题
    func getDailyChallenge() async throws -> DailyChallenge {
        struct Response: Codable {
            struct Data: Codable {
                let todayRecord: [TodayRecord]

                struct TodayRecord: Codable {
                    let date: String
                    let question: QuestionNode

                    struct QuestionNode: Codable {
                        let questionId: String
                        let questionFrontendId: String
                        let title: String
                        let titleCn: String
                        let titleSlug: String
                        let difficulty: String
                        let isPaidOnly: Bool
                        let topicTags: [TagNode]
                        let acRate: Double

                        struct TagNode: Codable {
                            let name: String
                            let nameTranslated: String
                            let slug: String
                        }
                    }
                }
            }
            let data: Data
        }

        let query = """
        query questionOfToday {
            todayRecord {
                date
                question {
                    questionId
                    questionFrontendId
                    title
                    titleCn
                    titleSlug
                    difficulty
                    isPaidOnly
                    topicTags {
                        name
                        nameTranslated
                        slug
                    }
                    acRate
                }
            }
        }
        """

        let response: Response = try await network.graphQL(query: query)
        guard let record = response.data.todayRecord.first else {
            throw NetworkError.unknown(NSError(domain: "DailyChallenge", code: -1, userInfo: [NSLocalizedDescriptionKey: "未找到每日一题"]))
        }

        let q = record.question
        let problem = Problem(
            id: q.questionId,
            questionId: q.questionFrontendId,
            title: q.title,
            titleCn: q.titleCn,
            titleSlug: q.titleSlug,
            difficulty: Problem.Difficulty(rawValue: q.difficulty.uppercased()) ?? .easy,
            isPaidOnly: q.isPaidOnly,
            topicTags: q.topicTags.map { Tag(name: $0.name, nameTranslated: $0.nameTranslated, slug: $0.slug) },
            status: nil,
            acRate: q.acRate,
            content: nil,
            translatedContent: nil
        )

        return DailyChallenge(date: record.date, problem: problem)
    }

    // MARK: - 提交相关

    /// 运行代码测试
    func runCode(titleSlug: String, code: String, testCase: String) async throws -> RunResult {
        let params: [String: Any] = [
            "question_id": titleSlug,
            "lang": "swift",
            "typed_code": code,
            "data_input": testCase
        ]

        struct Response: Codable {
            let interpretId: String
        }

        let response: Response = try await network.request(
            path: "/problems/\(titleSlug)/interpret_solution/",
            method: .post,
            parameters: params
        )

        // 轮询获取结果
        return try await pollRunResult(interpretId: response.interpretId)
    }

    /// 提交代码
    func submitCode(titleSlug: String, code: String) async throws -> SubmitResult {
        let params: [String: Any] = [
            "question_id": titleSlug,
            "lang": "swift",
            "typed_code": code
        ]

        struct Response: Codable {
            let submissionId: Int
        }

        let response: Response = try await network.request(
            path: "/problems/\(titleSlug)/submit/",
            method: .post,
            parameters: params
        )

        // 轮询获取结果
        return try await pollSubmitResult(submissionId: String(response.submissionId))
    }

    // MARK: - 竞赛相关

    /// 获取最近的竞赛
    func getContests() async throws -> [Contest] {
        // 简化实现，实际需要根据 LeetCode API 调整
        struct Response: Codable {
            struct Data: Codable {
                let brightTitle: String
                let contests: [ContestNode]

                struct ContestNode: Codable {
                    let titleSlug: String
                    let title: String
                    let startTime: Int
                    let duration: Int
                    let description: String?
                }
            }
            let data: Data?
        }

        // 这里需要根据实际 API 调整
        return []
    }

    // MARK: - 私有辅助方法

    private func getCsrfToken() async throws -> String {
        // 创建支持 Cookie 的 URLSession
        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        config.httpCookieStorage = HTTPCookieStorage.shared
        let session = URLSession(configuration: config)
        
        // 访问登录页面获取 CSRF Token（而不是首页）
        let url = URL(string: "https://leetcode.cn/accounts/login/")!
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        
        let (_, response) = try await session.data(for: request)
        
        print("📝 CSRF 响应状态码: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
        
        if let httpResponse = response as? HTTPURLResponse,
           let headerFields = httpResponse.allHeaderFields as? [String: String] {
            let cookies = HTTPCookie.cookies(withResponseHeaderFields: headerFields, for: url)
            print("📝 收到的 Cookies: \(cookies.map { $0.name })")
            
            // LeetCode.cn 的 CSRF Token 可能在不同的 cookie 名称中
            let possibleNames = ["csrftoken", "csrfToken", "XSRF-TOKEN", "_xsrf"]
            for name in possibleNames {
                if let csrfCookie = cookies.first(where: { $0.name == name }) {
                    print("✅ 找到 CSRF Token: \(name)")
                    return csrfCookie.value
                }
            }
            
            // 尝试从 Set-Cookie 头中提取
            if let setCookie = headerFields["Set-Cookie"] {
                print("📝 Set-Cookie 头: \(setCookie)")
                if let match = setCookie.range(of: "csrftoken=([^;]+)", options: .regularExpression) {
                    let token = String(setCookie[match]).replacingOccurrences(of: "csrftoken=", with: "")
                    print("✅ 从 Set-Cookie 提取到 CSRF Token")
                    return token
                }
            }
        }
        
        print("❌ 无法获取 CSRF Token")
        throw NetworkError.unknown(NSError(domain: "CSRF", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法获取 CSRF Token，请检查网络连接"]))
    }

    private func getSessionId() async throws -> String {
        // 创建支持 Cookie 的 URLSession
        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        let session = URLSession(configuration: config)
        
        let url = URL(string: "https://leetcode.cn")!
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        
        let (_, response) = try await session.data(for: request)

        if let httpResponse = response as? HTTPURLResponse,
           let headerFields = httpResponse.allHeaderFields as? [String: String] {
            let cookies = HTTPCookie.cookies(withResponseHeaderFields: headerFields, for: url)
            print("📝 Session Cookies: \(cookies.map { $0.name })")
            
            let possibleNames = ["LEETCODE_SESSION", "leetcode_session", "session"]
            for name in possibleNames {
                if let sessionCookie = cookies.first(where: { $0.name == name }) {
                    print("✅ 找到 Session ID: \(name)")
                    return sessionCookie.value
                }
            }
        }

        print("⚠️ 未找到 Session，可能需要先登录")
        // Session 可能需要登录后才有，所以返回空字符串而不是抛出错误
        return ""
    }

    private func pollRunResult(interpretId: String) async throws -> RunResult {
        for _ in 0..<30 {
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5秒

            let result: RunResult = try await network.request(
                path: "/submissions/detail/\(interpretId)/check/"
            )

            if result.status != "PENDING" {
                return result
            }
        }

        throw NetworkError.unknown(NSError(domain: "Timeout", code: -1, userInfo: [NSLocalizedDescriptionKey: "运行超时"]))
    }

    private func pollSubmitResult(submissionId: String) async throws -> SubmitResult {
        for _ in 0..<30 {
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5秒

            let result: SubmitResult = try await network.request(
                path: "/submissions/detail/\(submissionId)/check/"
            )

            if result.status != "PENDING" {
                return result
            }
        }

        throw NetworkError.unknown(NSError(domain: "Timeout", code: -1, userInfo: [NSLocalizedDescriptionKey: "提交超时"]))
    }
}

