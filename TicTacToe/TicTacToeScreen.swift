//
//  TicTacToeScreen.swift
//  TicTacToe
//
//  Created by Ricky Vishwas on 06/05/26.
//

import SwiftUI
import AVFoundation

struct TicTacToeScreen: View {

    let mode: String

    var isComputerMode: Bool {
        mode == "ai"
    }

    @State private var board = Array(repeating: "", count: 9)
    @State private var currentPlayer = "X"
    @State private var winner: String? = nil
    @State private var isDraw = false

    @State private var xScore = 0
    @State private var oScore = 0

    @State private var showDialog = false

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

            VStack(spacing: 20) {

                Spacer()

                HStack(spacing: 40) {

                    VStack {
                        Image("playerx")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)

                        Text(isComputerMode ? "You X" : "Player X")
                            .foregroundColor(Color(red: 1.0, green: 0.98, blue: 0.67))

                        Text("Score: \(xScore)")
                            .font(.title2.bold())
                            .foregroundColor(Color(red: 1.0, green: 0.98, blue: 0.67))
                    }

                    VStack {
                        Image(isComputerMode ? "aio" : "playero")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)

                        Text(isComputerMode ? "AI O" : "Player O")
                            .foregroundColor(Color(red: 1.0, green: 0.98, blue: 0.67))

                        Text("Score: \(oScore)")
                            .font(.title2.bold())
                            .foregroundColor(Color(red: 1.0, green: 0.98, blue: 0.67))
                    }
                }

                Text(statusText)
                    .font(.title3.bold())
                    .foregroundColor(Color(red: 1.0, green: 0.98, blue: 0.67))

                VStack(spacing: 8) {

                    ForEach(0..<3, id: \.self) { row in

                        HStack(spacing: 8) {

                            ForEach(0..<3, id: \.self) { col in

                                let index = row * 3 + col

                                CellView(value: board[index]) {
                                    handleMove(index: index)
                                }
                            }
                        }
                    }
                }

                HStack(spacing: 16) {

                    Button("New Round") {
                        playSound("cllk")
                        resetBoard()
                    }
                    .buttonStyle(GameButtonStyle())

                    Button("Reset Score") {
                        playSound("cllk")
                        resetGame()
                    }
                    .buttonStyle(GameButtonStyle())
                }

                Spacer()
            }
            .padding()
        }
        .alert("Game Finished", isPresented: $showDialog) {

            Button("Play Again") {
                playSound("cllk")
                resetBoard()
            }

        } message: {
            Text(resultText)
        }
    }

    var statusText: String {

        if let winner {
            if isComputerMode {
                return winner == "X" ? "Winner: You" : "Winner: Computer"
            }
            return "Winner: \(winner)"
        }

        if isDraw {
            return "It's a Draw"
        }

        if isComputerMode && currentPlayer == "O" {
            return "Computer is thinking..."
        }

        return "Turn: \(currentPlayer)"
    }

    var resultText: String {

        if isDraw {
            return "It's a Draw"
        }

        if isComputerMode {
            return winner == "X" ? "You Win!" : "Computer Wins!"
        }

        return "Winner: \(winner ?? "")"
    }

    func handleMove(index: Int) {

        if board[index] != "" || winner != nil || isDraw {
            return
        }

        if isComputerMode && currentPlayer == "O" {
            return
        }

        playSound("click")

        board[index] = currentPlayer

        checkGame()

        if isComputerMode &&
            currentPlayer == "O" &&
            winner == nil &&
            !isDraw {

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {

                let move = getComputerMove(board: board)

                if move != -1 {

                    playSound("click")

                    board[move] = "O"

                    checkGame()
                }
            }
        }
    }

    func checkGame() {

        if let gameWinner = checkWinner(board: board) {

            winner = gameWinner

            if gameWinner == "X" {
                xScore += 1
            } else {
                oScore += 1
            }

            playSound("clk")

            showDialog = true

        } else if board.allSatisfy({ !$0.isEmpty }) {

            isDraw = true

            playSound("err")

            showDialog = true

        } else {

            currentPlayer = currentPlayer == "X" ? "O" : "X"
        }
    }

    func resetBoard() {

        board = Array(repeating: "", count: 9)
        currentPlayer = "X"
        winner = nil
        isDraw = false
    }

    func resetGame() {

        resetBoard()

        xScore = 0
        oScore = 0
    }

    func playSound(_ name: String) {

        var url = Bundle.main.url(forResource: name, withExtension: "mp3")

        if url == nil {
            url = Bundle.main.url(forResource: name, withExtension: "wav")
        }

        guard let soundURL = url else {
            print("Sound file not found")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.play()
        } catch {
            print(error.localizedDescription)
        }
    }
}

struct CellView: View {

    let value: String
    let onTap: () -> Void

    var body: some View {

        ZStack {

            RoundedRectangle(cornerRadius: 12)
                .fill(Color(red: 0.58, green: 0.83, blue: 0.89))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(red: 1.0, green: 0.98, blue: 0.67), lineWidth: 2)
                )

            Text(value)
                .font(.system(size: 56, weight: .bold))
                .foregroundColor(
                    value == "X"
                    ? Color(red: 0.70, green: 1.0, blue: 0.70)
                    : Color(red: 0.94, green: 0.54, blue: 0.96)
                )
        }
        .frame(width: 100, height: 100)
        .onTapGesture {
            onTap()
        }
    }
}

struct GameButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {

        configuration.label
            .padding()
            .frame(minWidth: 120)
            .background(Color(red: 1.0, green: 0.98, blue: 0.67))
            .foregroundColor(Color(red: 0.12, green: 0.23, blue: 0.32))
            .cornerRadius(14)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}

func checkWinner(board: [String]) -> String? {

    let patterns = [
        [0,1,2],
        [3,4,5],
        [6,7,8],
        [0,3,6],
        [1,4,7],
        [2,5,8],
        [0,4,8],
        [2,4,6]
    ]

    for pattern in patterns {

        let a = pattern[0]
        let b = pattern[1]
        let c = pattern[2]

        if !board[a].isEmpty &&
            board[a] == board[b] &&
            board[b] == board[c] {

            return board[a]
        }
    }

    return nil
}

func getComputerMove(board: [String]) -> Int {

    let emptyCells = board.indices.filter {
        board[$0].isEmpty
    }

    for cell in emptyCells {

        var testBoard = board
        testBoard[cell] = "O"

        if checkWinner(board: testBoard) == "O" {
            return cell
        }
    }

    for cell in emptyCells {

        var testBoard = board
        testBoard[cell] = "X"

        if checkWinner(board: testBoard) == "X" {
            return cell
        }
    }

    if board[4].isEmpty {
        return 4
    }

    let corners = [0,2,6,8].filter {
        board[$0].isEmpty
    }

    if let randomCorner = corners.randomElement() {
        return randomCorner
    }

    return emptyCells.first ?? -1
}
