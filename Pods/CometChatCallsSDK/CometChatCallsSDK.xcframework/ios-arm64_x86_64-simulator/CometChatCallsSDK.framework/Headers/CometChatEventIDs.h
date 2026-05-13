// CometChatEventIDs.h
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CometChatEventIDs : NSObject

// Session status events
extern NSString * const onConnectionLost;
extern NSString * const onConnectionRestored;
extern NSString * const onSessionJoined;
extern NSString * const onSessionLeft;
extern NSString * const onConnectionClosed;
extern NSString * const onSessionTimedOut;

// Participant events
extern NSString * const onParticipantListChanged;
extern NSString * const onParticipantJoined;
extern NSString * const onParticipantLeft;
extern NSString * const onParticipantAudioMuted;
extern NSString * const onParticipantAudioUnmuted;
extern NSString * const onParticipantVideoPaused;
extern NSString * const onParticipantVideoResumed;
extern NSString * const onParticipantHandRaised;
extern NSString * const onParticipantHandLowered;
extern NSString * const onParticipantStartedScreenShare;
extern NSString * const onParticipantStoppedScreenShare;
extern NSString * const onParticipantStartedRecording;
extern NSString * const onParticipantStoppedRecording;
extern NSString * const onDominantSpeakerChanged;

// Media events
extern NSString * const onRecordingStarted;
extern NSString * const onRecordingStopped;
extern NSString * const onAudioModeChanged;
extern NSString * const onCameraFacingChanged;
extern NSString * const onAudioMuted;
extern NSString * const onAudioUnMuted;
extern NSString * const onVideoPaused;
extern NSString * const onVideoResumed;

// Button click events
extern NSString * const onLeaveSessionButtonClicked;
extern NSString * const onRaiseHandButtonClicked;
extern NSString * const onShareInviteButtonClicked;
extern NSString * const onChangeLayoutButtonClicked;
extern NSString * const onParticipantListButtonClicked;
extern NSString * const onToggleAudioButtonClicked;
extern NSString * const onToggleVideoButtonClicked;
extern NSString * const onSwitchCameraButtonClicked;
extern NSString * const onRecordingToggleButtonClicked;


//new events
extern NSString *const onChatButtonClicked;
extern NSString *const onCallLayoutChanged;
extern NSString *const onParticipantListVisible;
extern NSString *const onParticipantListHidden;
extern NSString *const onPictureInPictureLayoutEnabled;
extern NSString *const onPictureInPictureLayoutDisabled;
@end

NS_ASSUME_NONNULL_END
