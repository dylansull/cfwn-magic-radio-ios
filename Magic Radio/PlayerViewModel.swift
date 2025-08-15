//
//  PlayerViewModel.swift
//  Magic Radio
//
//  Created for iOS 15+ modernization
//

import Foundation
import Combine
import UIKit

/// ViewModel for managing player state and UI updates
@MainActor
class PlayerViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var currentSong: String = "Loading..."
    @Published var isPlaying: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var playButtonImage: UIImage?
    
    // MARK: - Private Properties
    
    private let radioService = RadioService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
        updatePlayButtonImage()
    }
    
    // MARK: - Public Methods
    
    /// Toggles radio playback
    func togglePlayback() {
        Task {
            await radioService.togglePlayback()
        }
    }
    
    /// Refreshes current song information
    func refreshCurrentSong() {
        Task {
            await radioService.fetchCurrentSong()
        }
    }
    
    // MARK: - Private Methods
    
    private func setupBindings() {
        radioService.$currentSong
            .assign(to: \.currentSong, on: self)
            .store(in: &cancellables)
        
        radioService.$isPlaying
            .sink { [weak self] isPlaying in
                self?.isPlaying = isPlaying
                self?.updatePlayButtonImage()
            }
            .store(in: &cancellables)
        
        radioService.$isLoading
            .assign(to: \.isLoading, on: self)
            .store(in: &cancellables)
        
        radioService.$errorMessage
            .assign(to: \.errorMessage, on: self)
            .store(in: &cancellables)
    }
    
    private func updatePlayButtonImage() {
        playButtonImage = UIImage(named: isPlaying ? "Pause_light_blue" : "Play_light_blue")
    }
}

// MARK: - Error Handling Extension

extension PlayerViewModel {
    
    /// Handles and displays errors to the user
    func handleError(_ error: Error) {
        errorMessage = error.localizedDescription
    }
    
    /// Clears current error message
    func clearError() {
        errorMessage = nil
    }
}