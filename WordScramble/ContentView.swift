//
//  ContentView.swift
//  WordScramble
//
//  Created by Abdullah Butt on 27/04/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var usedWords = [String]()
    @State private var rootWord: String = ""
    @State private var newWord: String = ""
    @State private var score: Int = 0          // ← NEW
    
    @State private var errorMessage: String = ""
    @State private var errorTitle: String = ""
    @State private var showingError: Bool = false
    var body: some View {
        NavigationStack {
            List{
                Section{
                    TextField("enter your word", text: $newWord)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section{
                    ForEach(usedWords, id: \.self) { word in
                        HStack{
                            Image(systemName: "\(word.count).circle")
                            Text(word)
                        }
                        
                    }
                }
                Section {                       // ← NEW
                    Text("Score: \(score)")
                            .font(.headline)
                        .foregroundStyle(.blue)
                                }
            }
            .navigationTitle(rootWord)
            .onSubmit(addNewWord)
            .onAppear(perform: startGame)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("New Word", action: startGame)
                }
            }
            .alert(errorTitle, isPresented: $showingError){ } message: {
                Text(errorMessage)
            }
        }
    }
    
    func addNewWord() {
        let answer = newWord.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard answer.count > 0 else { return }
        
        guard isOriginal(word: answer) else {
            wordError(title: "Word used already", message: "Be more orignal!")
            return
        }
        
        guard isPossible(word: answer) else {
            wordError(title: "Word not possible", message: "You can't spell that word from '\(rootWord)'!")
            return
        }
        
        guard isReal(word: answer) else {
            wordError(title: "Word not recognized", message: "That isn't a real word!")
            return
        }
        guard answer.count > 2 else {
            wordError(title: "Word too short", message: "Please enter a longer word!")
            return
        }
        
        withAnimation {
            usedWords.insert(answer, at: 0)
        }
        score += answer.count                  // ← NEW

        newWord = ""
    }
    
    func startGame() {
        if let startWordsURL = Bundle.main.url(forResource: "start", withExtension: "txt") {
            if let startWords = try? String(contentsOf: startWordsURL, encoding: .utf8) {
                let allWords = startWords.split(separator: "\n").map(String.init)
                rootWord = allWords.randomElement() ?? "silkworm"
                usedWords = []                 // ← NEW (clear old words on new game)
                score = 0                      // ← NEW
                return
            }
        }
        fatalError("could not load start.txt from bundle.")
    }
    func isOriginal (word: String) -> Bool {
        !usedWords.contains(word)
    }
    
    func isPossible(word: String) -> Bool {
        
        var tempWord = rootWord
        
        for letter in word {
            if let pos = tempWord.firstIndex(of: letter) {
                tempWord.remove(at: pos)
            } else {
                return false
            }
        }
        return true
    }
    func isReal(word: String) -> Bool {
        let checker = UITextChecker()
        let range = NSRange(location: 0, length: word.utf16.count)
        let misspelledRange = checker.rangeOfMisspelledWord(in: word, range: range, startingAt: 0, wrap: false, language: "en")
        return misspelledRange.location == NSNotFound
    }
    func wordError (title: String, message: String) {
        errorMessage = message
        errorTitle = title
        showingError = true
    }
    
}

#Preview {
    ContentView()
}
