//
//  APIConfig.swift
//  Crypto
//
//  Created by Sahil Prasad on 07/11/26.
//

import Foundation

enum APIConfig {
    
    static var newsDataAPIKey: String {
        value(for: "NEWS_API") ?? "YOUR_API_KEY_HERE"
    }
    
    private static let parsedConfigValues: [String: String] = loadConfigFileValues()
    
    private static func value(for key: String) -> String? {
        // 1. Check Xcode Scheme Environment Variables
        if let envValue = ProcessInfo.processInfo.environment[key]?.trimmingCharacters(in: .whitespacesAndNewlines),
           isValidSecret(envValue) {
            return envValue
        }
        
        // 2. Check Info.plist (if injected via .xcconfig build settings)
        if let plistValue = Bundle.main.object(forInfoDictionaryKey: key) as? String {
            let trimmed = plistValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if isValidSecret(trimmed) {
                return trimmed
            }
        }
        
        // 3. Check local git-ignored secret.xconfig / Secrets.plist
        if let configValue = parsedConfigValues[key], isValidSecret(configValue) {
            return configValue
        }
        
        return nil
    }
    
    private static func isValidSecret(_ value: String) -> Bool {
        !value.isEmpty &&
        !value.hasPrefix("$(") &&
        !value.hasPrefix("YOUR_") &&
        value != "REPLACE_ME"
    }
    
    private static func loadConfigFileValues() -> [String: String] {
        var result: [String: String] = [:]
        
        // Check Secrets.plist in main bundle if present
        if let plistURL = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
           let data = try? Data(contentsOf: plistURL),
           let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: String] {
            for (k, v) in dict {
                result[k] = v.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        
        // Check secret.xconfig in main bundle or local source directory during Debug builds
        var candidateURLs: [URL] = []
        if let bundledURL = Bundle.main.url(forResource: "secret", withExtension: "xconfig") {
            candidateURLs.append(bundledURL)
        }
        #if DEBUG
        let sourceDirURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // Utilities
            .deletingLastPathComponent() // Crypto
            .appendingPathComponent("secret.xconfig")
        candidateURLs.append(sourceDirURL)
        #endif
        
        for url in candidateURLs {
            if let contents = try? String(contentsOf: url, encoding: .utf8) {
                for line in contents.components(separatedBy: .newlines) {
                    let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmedLine.isEmpty, !trimmedLine.hasPrefix("//"), !trimmedLine.hasPrefix("#") else {
                        continue
                    }
                    let parts = trimmedLine.split(separator: "=", maxSplits: 1)
                    guard parts.count == 2 else { continue }
                    let key = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
                    let rawVal = parts[1]
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
                    if !key.isEmpty && !rawVal.isEmpty {
                        result[key] = rawVal
                    }
                }
                break
            }
        }
        
        return result
    }
}
