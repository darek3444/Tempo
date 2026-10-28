//
//  ContentView.swift
//  Tempo
//
//  Created by Darek Strzepek on 28/10/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        Color.clear
            .frame(width: 320 - 32, height: 160)
            .padding(16)
            .background(Color(red: 0x2A / 255, green: 0x2A / 255, blue: 0x2C / 255).opacity(0.85))
            .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
