//
//  ContentView.swift
//  harper-desktop
//
//  Created by Lukas Werner on 7/29/25.
//

import SwiftUI
import HarperSwift

struct ContentView: View {
    @State var content: String = "ther e are some issues in this documet"
    @State private var grammarIssues: [HarperSwift.Harper.Lint] = []
    
    var body: some View {
        HStack {
            TextEditor(text: $content)
                .font(.system(size: 14))
                .border(Color.gray, width: 1)
                .frame(minHeight: 200)
                .onChange(of: content) { _ in
                    checkGrammarInRealTime()
                }
            if !grammarIssues.isEmpty {
                List {
                    ForEach(grammarIssues.indices, id: \.self) { index in
                        GrammarLintView(
                            issue: grammarIssues[index],
                        )
                    }
                }
            }
        }
    }
    
    private func checkGrammarInRealTime() {
        // Debounce the real-time checking to avoid performance issues
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if !content.isEmpty {
                let doc = Harper.Document(text: content)!
                let lintGroup = Harper.LintGroup()!
                let lints = doc.getLints(lintGroup: lintGroup)
                grammarIssues = lints
            } else {
                grammarIssues = []
            }
        }
    }
}

struct GrammarLintView: View {
    let issue: HarperSwift.Harper.Lint
    
    var body: some View {
        VStack {
            HStack {
                Text(issue.message()!)
                    .font(.system(size: 14, weight: .medium))
                Spacer()
            }
            VStack {
                ForEach(0..<issue.suggestionCount()) { i in
                    HStack{
                        Text(issue.suggestionText(at: i) ?? "")
                            
                        Spacer()
                    }.padding(.leading, 10)
                }
            }
        }
    }
    
    
}

#Preview {
    ContentView()
}
