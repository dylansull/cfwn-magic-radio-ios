//
//  RadioService.swift
//  Magic Radio
//
//  Created for iOS 15+ modernization
//

import Foundation
import AVFoundation
import Combine
import MediaPlayer

/// Service responsible for radio streaming and metadata
class RadioService: ObservableObject {
    
    // MARK: - Properties
    
    static let shared = RadioService()
    
    @Published var currentSong: String = "Loading..."
    @Published var isPlaying: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let baseURL = "https://radius9999.radioca.st"
    private var player: AVPlayer?
    private var cancellables = Set<AnyCancellable>()
    private let session = URLSession.shared
    
    // MARK: - Initialization
    
    init() {
        setupAudioSession()
        setupRemoteCommandCenter()
    }
    
    deinit {
        stopPlayback()
        cancellables.removeAll()
    }
    
    // MARK: - Public Methods
    
    /// Starts radio playback
    func startPlayback() async {
        // Stop any existing playback first
        stopPlayback()
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            guard let url = URL(string: baseURL) else {
                throw RadioError.invalidURL
            }
            
            // Reactivate audio session for new playback
            try AVAudioSession.sharedInstance().setActive(true)
            
            let playerItem = AVPlayerItem(url: url)
            player = AVPlayer(playerItem: playerItem)
            
            // Add observer for player item status to handle buffering
            addPlayerItemObserver(playerItem)
            
            await MainActor.run {
                player?.play()
                isPlaying = true
                // Keep loading true until player is ready to play
            }
            
            setupNowPlayingInfo()
            await fetchCurrentSong()
            
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    /// Pauses radio playback (keeps player alive for quick resume)
    func pausePlayback() {
        player?.pause()
        isPlaying = false
        setupNowPlayingInfo() // Update now playing info to show paused state
    }
    
    /// Resumes radio playback if player exists, otherwise starts fresh
    func resumePlayback() async {
        if let player = player {
            // Player exists, just resume
            await MainActor.run {
                player.play()
                isPlaying = true
            }
            setupNowPlayingInfo()
        } else {
            // No player, start fresh
            await startPlayback()
        }
    }
    
    /// Completely stops radio playback and cleans up resources
    func stopPlayback() {
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
        isPlaying = false
        isLoading = false
        
        // Deactivate audio session to stop background playback
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("Failed to deactivate audio session: \(error)")
        }
    }
    
    /// Toggles playback state (pause/resume for quick response)
    func togglePlayback() async {
        if isPlaying {
            pausePlayback()
        } else {
            await resumePlayback()
        }
    }
    
    /// Fetches current song information
    func fetchCurrentSong() async {
        guard let url = URL(string: "\(baseURL)/currentsong?sid=#") else { return }
        
        do {
            let (data, _) = try await session.data(from: url)
            let songInfo = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespaces) ?? "Magic Radio"
            
            await MainActor.run {
                currentSong = "Now Playing: \n\n\(songInfo)"
                // Update notification with new song info
                setupNowPlayingInfo()
            }
        } catch {
            print("Failed to fetch current song: \(error)")
        }
    }
    
    // MARK: - Private Methods
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func setupRemoteCommandCenter() {
        let commandCenter = MPRemoteCommandCenter.shared()
        
        commandCenter.playCommand.isEnabled = true
        commandCenter.playCommand.addTarget { [weak self] (event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus in
            Task {
                await self?.resumePlayback()
            }
            return .success
        }
        
        commandCenter.pauseCommand.isEnabled = true
        commandCenter.pauseCommand.addTarget { [weak self] (event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus in
            self?.pausePlayback()
            return .success
        }
    }
    
    private func addPlayerItemObserver(_ playerItem: AVPlayerItem) {
        // Observe player item status for buffering
        playerItem.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                switch status {
                case .readyToPlay:
                    self?.isLoading = false
                    print("Player ready to play")
                case .failed:
                    self?.isLoading = false
                    self?.isPlaying = false
                    self?.errorMessage = "Playback failed"
                    print("Player failed: \(playerItem.error?.localizedDescription ?? "Unknown error")")
                case .unknown:
                    self?.isLoading = true
                    print("Player status unknown")
                @unknown default:
                    self?.isLoading = false
                }
            }
            .store(in: &cancellables)
            
        // Observe buffer status for loading indicator
        playerItem.publisher(for: \.isPlaybackBufferEmpty)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isEmpty in
                if isEmpty && self?.isPlaying == true {
                    self?.isLoading = true
                }
            }
            .store(in: &cancellables)
            
        playerItem.publisher(for: \.isPlaybackLikelyToKeepUp)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLikelyToKeepUp in
                if isLikelyToKeepUp && self?.isPlaying == true {
                    self?.isLoading = false
                }
            }
            .store(in: &cancellables)
    }
    
    private func setupNowPlayingInfo() {
        var nowPlayingInfo = [String: Any]()
        
        // Extract the actual song title
        let songTitle = currentSong.replacingOccurrences(of: "Now Playing: \n\n", with: "")
        
        // Primary display info
        nowPlayingInfo[MPMediaItemPropertyTitle] = songTitle.isEmpty ? "Magic Radio" : songTitle
        nowPlayingInfo[MPMediaItemPropertyArtist] = "CFWN Radio"
        nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = "Live Stream - Magic Radio"
        nowPlayingInfo[MPMediaItemPropertyAlbumArtist] = "CFWN"
        nowPlayingInfo[MPMediaItemPropertyGenre] = "Radio"
        nowPlayingInfo[MPMediaItemPropertyComposer] = "CFWN Broadcasting"
        
        // Use the high-quality NotificationIcon (now contains the large background image)
        if let image = UIImage(named: "NotificationIcon") {
            let artwork = MPMediaItemArtwork(boundsSize: image.size) { size in
                // Return high quality image at requested size
                UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
                image.draw(in: CGRect(origin: .zero, size: size))
                let scaledImage = UIGraphicsGetImageFromCurrentImageContext()
                UIGraphicsEndImageContext()
                return scaledImage ?? image
            }
            nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
        }
        
        // Force media type to be recognized as music, not live stream
        nowPlayingInfo[MPMediaItemPropertyMediaType] = MPMediaType.music.rawValue
        nowPlayingInfo[MPNowPlayingInfoPropertyIsLiveStream] = false
        nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = 300.0
        nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = 0.0
        nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0
        
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
        MPNowPlayingInfoCenter.default().playbackState = isPlaying ? .playing : .paused
    }
}

// MARK: - RadioError

enum RadioError: LocalizedError {
    case invalidURL
    case networkError
    case playbackError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid radio stream URL"
        case .networkError:
            return "Network connection error"
        case .playbackError:
            return "Playback error occurred"
        }
    }
}