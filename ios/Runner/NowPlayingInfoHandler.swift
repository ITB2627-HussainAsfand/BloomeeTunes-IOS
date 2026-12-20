import Foundation
import AVFoundation
import MediaPlayer

// MethodChannel handler for iOS NowPlayingInfoCenter and MPRemoteCommandCenter
class NowPlayingInfoHandler: NSObject {

  // Called from Flutter via MethodChannel
  @objc
  func updateNowPlayingInfo(
    _ call: FlutterMethodCall,
    result: @escaping FlutterResult
  ) {
    // Update NowPlayingInfoCenter with current playback state
    // This is called from the BloomeeMusicPlayer when playback state changes

    let nowPlayingInfo = MPNowPlayingInfoCenter.default()

    // Set the default values
    nowPlayingInfo.nowPlaying = false
    nowPlayingInfo.playbackState = .stopped

    // Set application audio session category to playthrough so music plays in background
    do {
      try AVAudioSession.sharedInstance().setCategory(
        AVAudioSession.Category.playback,
        options: [AVAudioSession.CategoryOptions.mixWithOthers, AVAudioSession.CategoryOptions.allowAirPlay]
      )
      try AVAudioSession.sharedInstance().setActive(true)
    } catch {
      debugPrint("Failed to set audio session category: \(error)")
    }

    result(nil)
  }

  @objc
  func setNowPlayingInfo(
    _ call: FlutterMethodCall,
    result: @escaping FlutterResult
  ) {
    guard let arguments = call.arguments as? Dictionary<String, AnyObject>,
          let trackTitle = arguments["title"] as? String,
          let trackArtist = arguments["artist"] as? String,
          let trackDuration = arguments["duration"] as? NSNumber else {
      result(FlutterError(
        code: "invalid_arguments",
        message: "Missing required arguments: title, artist, duration",
        details: nil
      ))
      return
    }

    let nowPlayingInfo = MPNowPlayingInfoCenter.default()

    // Set basic info
    nowPlayingInfo.nowPlaying = true
    nowPlayingInfo.title = trackTitle
    nowPlayingInfo.artist = trackArtist
    nowPlayingInfo.playbackState = .playing

    // Set duration
    if trackDuration.intValue > 0 {
      nowPlayingInfo.duration = trackDuration.doubleValue
    }

    // Set elapsed time if provided
    if let elapsed = arguments["elapsedTime"] as? NSNumber {
      nowPlayingInfo.elapsedTime = elapsed.doubleValue
    }

    // Set playback rate
    if let rate = arguments["playbackRate"] as? NSNumber {
      nowPlayingInfo.rate = rate.doubleValue
    }

    // Set icon now playing
    if let artworkData = arguments["artworkData"] as? Data,
       let artworkImage = UIImage(data: artworkData) {
      nowPlayingInfo.nowPlayingInfoItemArtwork = artworkImage
      if let artworkData2 = arguments["artworkData"] as? Data {
        nowPlayingInfo.nowPlayingInfoArtwork = artworkData2
      }
    }

    // Set route background playback
    nowPlayingInfo.playbackOptions = MPNowPlayingInfoPlaybackOptions.rawData

    // Enable now playing info update
    MPNowPlayingInfoCenter.default().nowPlaying = nowPlayingInfo

    // Configure remote command center
    setupRemoteCommandCenter()

    result(nil)
  }

  // Sets up the MPRemoteCommandCenter for lock screen and control center controls
  private func setupRemoteCommandCenter() {
    let commandCenter = MPRemoteCommandCenter.shared()

    // Play command
    commandCenter.playCommand.addTarget { [weak self] event in
      self?.handlePlayCommand()
      return .success
    }

    // Pause command
    commandCenter.pauseCommand.addTarget { [weak self] event in
      self?.handlePauseCommand()
      return .success
    }

    // Next track command
    commandCenter.nextTrackCommand.addTarget { [weak self] event in
      self?.handleNextTrackCommand()
      return .success
    }

    // Previous track command
    commandCenter.previousTrackCommand.addTarget { [weak self] event in
      self?.handlePreviousTrackCommand()
      return .success
    }

    // Seek command (for seek bar interaction)
    commandCenter.seekToPlaybackTimeCommand.addTarget { [weak self] event in
      guard let playbackEvent = event as? MPSeekToPlaybackTimeCommandEvent else {
        return .commandFailed
      }
      // Handle seek - would need to call back to Flutter
      return .success
    }
  }

  // Handle play command from lock screen/control center
  @objc
  private func handlePlayCommand() {
    // Would trigger playback resume via MethodChannel
    debugPrint("Play command received - would resume playback")
  }

  // Handle pause command from lock screen/control center
  @objc
  private func handlePauseCommand() {
    // Would trigger playback pause via MethodChannel
    debugPrint("Pause command received - would pause playback")
  }

  // Handle next track command
  @objc
  private func handleNextTrackCommand() {
    // Would trigger next track via MethodChannel
    debugPrint("Next track command received")
  }

  // Handle previous track command
  @objc
  private func handlePreviousTrackCommand() {
    // Would trigger previous track via MethodChannel
    debugPrint("Previous track command received")
  }
}

// Global handler instance
var handler: NowPlayingInfoHandler?

// Initialize the handler
func initializeNowPlayingHandler() {
  handler = NowPlayingInfoHandler()
}

// Cleanup
func cleanupNowPlayingHandler() {
  handler = nil
}