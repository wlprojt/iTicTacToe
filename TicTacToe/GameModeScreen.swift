//
//  GameModeScreen.swift
//  TicTacToe
//
//  Created by Ricky Vishwas on 06/05/26.
//

import SwiftUI
import AVFoundation

struct GameModeScreen: View {
    
    @State private var audioPlayer: AVAudioPlayer?
    
    var body: some View {
        ZStack {
            
            LinearGradient(
                colors: [
                    Color(red: 0.12, green: 0.23, blue: 0.32),
                    Color(red: 0.58, green: 0.83, blue: 0.89),
                    Color(red: 0.58, green: 0.83, blue: 0.89),
                    Color(red: 0.12, green: 0.23, blue: 0.32)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 25) {
                
                Image("tictactoe")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 400, height: 100)
                    .offset(y: -50)
                
                NavigationLink(value: "pvp") {
                    Image("pvsp")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                }
                .simultaneousGesture(TapGesture().onEnded {
                    playClickSound()
                })
                
                NavigationLink(value: "ai") {
                    Image("pvsai")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                }
                .simultaneousGesture(TapGesture().onEnded {
                    playClickSound()
                })
            }
            .padding(24)
        }
        .navigationBarBackButtonHidden(true)
    }
    
    func playClickSound() {
        guard let url = Bundle.main.url(forResource: "cllk", withExtension: "mp3") else {
            print("Sound file not found")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
        } catch {
            print("Sound error: \(error.localizedDescription)")
        }
    }
}
