//
//  ViewController.swift
//  Magic Radio
//
//  Created by BlackFruitApps on 2/26/19.
//  Modernized for iOS 15+ with best practices
//

import UIKit
import AVFoundation
import MediaPlayer
import Combine

/// Main view controller for Magic Radio app
/// Handles radio streaming, playback controls, and user interface
class ViewController: UIViewController {
    
    // MARK: - Properties
    
    private var cancellables = Set<AnyCancellable>()
    private var radioService = RadioService.shared
    private var playerViewModel = PlayerViewModel()
    
    // MARK: - IBOutlets
    
    @IBOutlet weak var currentTitle: UILabel! {
        didSet {
            setupCurrentTitleLabel()
        }
    }
    
    @IBOutlet weak var playPauseButton: UIButton! {
        didSet {
            setupPlayPauseButton()
        }
    }

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        checkNetworkConnectivity()
    }
    
    // MARK: - Setup Methods
    
    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        setupAccessibility()
    }
    
    private func setupCurrentTitleLabel() {
        currentTitle.numberOfLines = 0  // Allow multiple lines to show full text
        currentTitle.textAlignment = .center
        currentTitle.font = UIFont.systemFont(ofSize: 14, weight: .regular) // Regular system font, not italic
        currentTitle.textColor = UIColor.white // White color
        currentTitle.accessibilityLabel = "Current song information"
        
        // Enable proper text wrapping to show full content
        currentTitle.lineBreakMode = .byWordWrapping  // Changed from byClipping to show full text
        currentTitle.adjustsFontSizeToFitWidth = false
    }
    
    private func setupPlayPauseButton() {
        playPauseButton.layer.cornerRadius = 8
        playPauseButton.contentMode = .scaleAspectFit // Maintain aspect ratio
        playPauseButton.imageView?.contentMode = .scaleAspectFit // Ensure image maintains ratio
        playPauseButton.accessibilityLabel = "Play pause button"
        playPauseButton.accessibilityHint = "Tap to play or pause the radio"
    }
    
    private func setupAccessibility() {
        view.accessibilityLabel = "Magic Radio Player"
        currentTitle.accessibilityTraits = .updatesFrequently
    }
    
    private func updateCurrentTitleWithFormatting(_ text: String) {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = -10 // REDUCE space between "Now Playing:" and song title
        paragraphStyle.paragraphSpacing = 0 // No paragraph spacing
        paragraphStyle.alignment = .center
        
        currentTitle.attributedText = NSAttributedString(
            string: text,
            attributes: [
                .paragraphStyle: paragraphStyle,
                .font: UIFont.systemFont(ofSize: 14, weight: .regular),
                .foregroundColor: UIColor.white
            ]
        )
        
        // No marquee effect - just show full text with wrapping
    }
    
    // Marquee effect removed - using text wrapping instead to show full song titles
    
    private func setupBindings() {
        // Bind ViewModel to UI
        playerViewModel.$currentSong
            .receive(on: DispatchQueue.main)
            .sink { [weak self] song in
                self?.updateCurrentTitleWithFormatting(song)
            }
            .store(in: &cancellables)
        
        playerViewModel.$playButtonImage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                self?.playPauseButton.setImage(image, for: .normal)
            }
            .store(in: &cancellables)
        
        playerViewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.playPauseButton.isEnabled = !isLoading
                // Removed loading text display - just manage button state
            }
            .store(in: &cancellables)
        
        playerViewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                if let error = errorMessage {
                    self?.showError(error)
                }
            }
            .store(in: &cancellables)
        
        // Start initial playback
        playerViewModel.togglePlayback()
    }
    
    // MARK: - Network Connectivity
    
    private func checkNetworkConnectivity() {
        if !Reachability.isConnectedToNetwork() {
            showNetworkError()
        }
    }
    
    private func showNetworkError() {
        let alert = UIAlertController(
            title: "No Internet Connection",
            message: "Magic Radio requires an internet connection to stream music. Please check your connection and try again.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.checkNetworkConnectivity()
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    // MARK: - UI Feedback
    
    // Loading indicators removed - no longer displaying loading text
    
    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.playerViewModel.clearError()
        })
        
        present(alert, animated: true)
    }
    
    // MARK: - Actions
    
    @IBAction func onPlayPauseClicked(_ sender: UIButton) {
        // Add haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        playerViewModel.togglePlayback()
    }
}

