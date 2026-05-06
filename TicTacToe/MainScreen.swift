//
//  MainScreen.swift
//  TicTacToe
//
//  Created by Ricky Vishwas on 06/05/26.
//

import SwiftUI

struct MainScreen: View {
    var body: some View {
        NavigationStack {
            GameModeScreen()
                .navigationDestination(for: String.self) { mode in
                    TicTacToeScreen(mode: mode)
                }
        }
    }
}
