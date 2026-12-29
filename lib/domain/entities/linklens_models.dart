import 'evidence.dart';

enum RelationshipState {
  publiclyStated,
  publicAssociation,
  frequentCollaboration,
  appearedTogether,
  insufficientEvidence,
}

extension RelationshipStateX on RelationshipState {
  String get label {
    switch (this) {
      case RelationshipState.publiclyStated:
        return 'Publicly stated relationship';
      case RelationshipState.publicAssociation:
        return 'Public association';
      case RelationshipState.frequentCollaboration:
        return 'Frequent collaboration';
      case RelationshipState.appearedTogether:
        return 'Appeared together publicly';
      case RelationshipState.insufficientEvidence:
        return 'Insufficient evidence';
    }
  }
}

enum InformationFreshness {
  recentlyVerified,
  potentiallyOutdated,
  oldInformation,
  unknown,
}

class InterestItem {
  final String topic;
  final String category;
  final double scoreRatio; // 0.0 - 1.0 for bar visualization
  final int evidenceCount;
  final int videoCount;
  final int repoCount;
  final int articleCount;
  final List<Evidence> evidences;

  const InterestItem({
    required this.topic,
    required this.category,
    required this.scoreRatio,
    required this.evidenceCount,
    this.videoCount = 0,
    this.repoCount = 0,
    this.articleCount = 0,
    required this.evidences,
  });
}

class TimelineEvent {
  final String id;
  final String year;
  final String date;
  final String title;
  final String category; // 'Work', 'Education', 'Travel', 'Media', 'Posts', 'Videos', 'Projects'
  final String source;
  final String platform;
  final String? url;
  final Evidence evidence;
  final bool isCurrent;
  final InformationFreshness freshness;

  const TimelineEvent({
    required this.id,
    required this.year,
    required this.date,
    required this.title,
    required this.category,
    required this.source,
    required this.platform,
    this.url,
    required this.evidence,
    this.isCurrent = false,
    this.freshness = InformationFreshness.recentlyVerified,
  });
}

class PublicStoryStep {
  final String id;
  final String year;
  final String icon;
  final String title;
  final String subtitle;
  final String detail;
  final String source;
  final String originalUrl;
  final Evidence evidence;

  const PublicStoryStep({
    required this.id,
    required this.year,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.source,
    required this.originalUrl,
    required this.evidence,
  });
}

class TopicYearScore {
  final String topic;
  final int score; // 1-10 intensity
  final int references;

  const TopicYearScore({
    required this.topic,
    required this.score,
    required this.references,
  });
}

class InterestEvolutionYear {
  final String year;
  final List<TopicYearScore> topics;

  const InterestEvolutionYear({
    required this.year,
    required this.topics,
  });
}

class ContentDNATopic {
  final String name;
  final double percentage;
  final int referenceCount;
  final List<Evidence> evidences;

  const ContentDNATopic({
    required this.name,
    required this.percentage,
    required this.referenceCount,
    required this.evidences,
  });
}

class PathHop {
  final String entityName;
  final String entityType; // 'Person', 'Company', 'School', 'Project'
  final String relationshipToNext;
  final String evidenceSummary;

  const PathHop({
    required this.entityName,
    required this.entityType,
    required this.relationshipToNext,
    required this.evidenceSummary,
  });
}

class ConnectionPath {
  final String id;
  final String sourcePerson;
  final String targetPerson;
  final int hopsCount;
  final List<PathHop> hops;
  final List<Evidence> supportingEvidences;
  final String dates;

  const ConnectionPath({
    required this.id,
    required this.sourcePerson,
    required this.targetPerson,
    required this.hopsCount,
    required this.hops,
    required this.supportingEvidences,
    required this.dates,
  });
}

class CommonGroundData {
  final String company;
  final String education;
  final String technology;
  final String media;
  final String music;
  final String event;
  final int mutualConnectionsCount;
  final List<String> mutualConnections;

  const CommonGroundData({
    required this.company,
    required this.education,
    required this.technology,
    required this.media,
    required this.music,
    required this.event,
    required this.mutualConnectionsCount,
    required this.mutualConnections,
  });
}

class MentionNetworkItem {
  final String entityName;
  final String entityType;
  final String directionalRole; // 'MENTIONED', 'MENTIONED BY', 'COLLABORATED WITH', 'APPEARED WITH'
  final String context;
  final String date;
  final String platform;
  final Evidence evidence;

  const MentionNetworkItem({
    required this.entityName,
    required this.entityType,
    required this.directionalRole,
    required this.context,
    required this.date,
    required this.platform,
    required this.evidence,
  });
}

class ConflictingInfoItem {
  final String topic;
  final String claimA;
  final String sourceA;
  final String dateA;
  final String claimB;
  final String sourceB;
  final String dateB;
  final String note;

  const ConflictingInfoItem({
    required this.topic,
    required this.claimA,
    required this.sourceA,
    required this.dateA,
    required this.claimB,
    required this.sourceB,
    required this.dateB,
    required this.note,
  });
}

class ProfileChangeItem {
  final String id;
  final String changeType; // 'added', 'removed', 'updated'
  final String title;
  final String detail;
  final String date;
  final String source;
  final Evidence evidence;

  const ProfileChangeItem({
    required this.id,
    required this.changeType,
    required this.title,
    required this.detail,
    required this.date,
    required this.source,
    required this.evidence,
  });
}

class DataCoverageMetrics {
  final double identityCoverage;
  final double careerCoverage;
  final double educationCoverage;
  final double projectsCoverage;
  final double mediaCoverage;
  final double activityCoverage;
  final int totalSourcesCount;

  const DataCoverageMetrics({
    required this.identityCoverage,
    required this.careerCoverage,
    required this.educationCoverage,
    required this.projectsCoverage,
    required this.mediaCoverage,
    required this.activityCoverage,
    required this.totalSourcesCount,
  });
}

class PublicNotificationItem {
  final String id;
  final String title;
  final String description;
  final String timestamp;
  final String platform;
  final String category; // 'Project', 'Video', 'Article', 'Verification'
  final bool isRead;

  const PublicNotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.platform,
    required this.category,
    this.isRead = false,
  });
}

class ResearchCanvasNode {
  final String id;
  final String title;
  final String category; // 'Person', 'Company', 'Video', 'Article', 'Note'
  final String subtitle;
  final double x;
  final double y;
  final List<String> tags;
  final String? note;

  const ResearchCanvasNode({
    required this.id,
    required this.title,
    required this.category,
    required this.subtitle,
    required this.x,
    required this.y,
    required this.tags,
    this.note,
  });
}

class PublicConnection {
  final String id;
  final String targetPersonId;
  final String targetName;
  final String targetRole;
  final String targetAvatar;
  final String relationshipLabel; // e.g. "Worked with", "Studied with", "Collaborated with", "Appeared with"
  final RelationshipState relationshipState;
  final String sharedContext;
  final String evidenceStrength; // 'HIGH', 'MEDIUM', 'LOW'
  final List<Evidence> evidences;

  const PublicConnection({
    required this.id,
    required this.targetPersonId,
    required this.targetName,
    required this.targetRole,
    required this.targetAvatar,
    required this.relationshipLabel,
    this.relationshipState = RelationshipState.publicAssociation,
    required this.sharedContext,
    required this.evidenceStrength,
    required this.evidences,
  });
}

class IdentityMatrixRow {
  final String platform;
  final String username;
  final String profileUrl;
  final bool hasAvatar;
  final bool hasBioMatch;
  final bool hasCrossLinks;
  final ConfidenceLevel confidence;
  final String verificationNotes;

  const IdentityMatrixRow({
    required this.platform,
    required this.username,
    required this.profileUrl,
    required this.hasAvatar,
    required this.hasBioMatch,
    required this.hasCrossLinks,
    required this.confidence,
    required this.verificationNotes,
  });
}

class WhyOverlapItem {
  final String title;
  final String description;
  final String overlapStrength; // 'Strong public overlap', 'Moderate public overlap', 'Limited public overlap'
  final int evidenceCount;
  final String iconName;
  final List<Evidence> evidences;

  const WhyOverlapItem({
    required this.title,
    required this.description,
    required this.overlapStrength,
    required this.evidenceCount,
    required this.iconName,
    required this.evidences,
  });
}

class ActivityItem {
  final String id;
  final String platform;
  final String title;
  final String date;
  final String excerpt;
  final String contentType; // 'Video', 'Article', 'Repository', 'Public Post', 'Conference Talk'
  final String sourceUrl;
  final List<String> topics;
  final Evidence evidence;

  const ActivityItem({
    required this.id,
    required this.platform,
    required this.title,
    required this.date,
    required this.excerpt,
    required this.contentType,
    required this.sourceUrl,
    required this.topics,
    required this.evidence,
  });
}

class YouTubeVideo {
  final String id;
  final String title;
  final String channel;
  final String views;
  final String date;
  final List<String> topics;
  final List<String> collaborators;
  final String thumbnailUrl;
  final String url;
  final String excerpt;

  const YouTubeVideo({
    required this.id,
    required this.title,
    required this.channel,
    required this.views,
    required this.date,
    required this.topics,
    required this.collaborators,
    required this.thumbnailUrl,
    required this.url,
    required this.excerpt,
  });
}

class PlaceEventItem {
  final String id;
  final String placeName;
  final String eventName;
  final String date;
  final String context;
  final String source;
  final String sourceUrl;
  final Evidence evidence;

  const PlaceEventItem({
    required this.id,
    required this.placeName,
    required this.eventName,
    required this.date,
    required this.context,
    required this.source,
    required this.sourceUrl,
    required this.evidence,
  });
}

class MediaMention {
  final String id;
  final String title;
  final String mediaType; // 'Movie', 'Book', 'Music', 'Podcast'
  final String mentionedIn; // e.g. "Public YouTube video (Aug 2026)"
  final String context;
  final Evidence evidence;

  const MediaMention({
    required this.id,
    required this.title,
    required this.mediaType,
    required this.mentionedIn,
    required this.context,
    required this.evidence,
  });
}

class ProjectItem {
  final String title;
  final String description;
  final List<String> technologies;
  final String url;

  const ProjectItem({
    required this.title,
    required this.description,
    required this.technologies,
    required this.url,
  });
}

class PersonProfile {
  final String id;
  final String name;
  final String handle;
  final String profession;
  final String company;
  final String locationMentioned;
  final String education;
  final String publicBio;
  final List<String> profileImages;
  final List<String> publicLinks;
  final List<String> platformBadges;
  final ConfidenceLevel identityConfidence;
  final String identityReason;
  final String publicSummary;
  final List<String> skills;
  final List<String> languages;
  final List<String> hobbies;
  final List<String> likes;
  final List<String> dislikes;
  final List<IdentityMatrixRow> identityMatrix;
  final List<InterestItem> interests;
  final List<TimelineEvent> timeline;
  final List<PublicConnection> connections;
  final List<WhyOverlapItem> overlaps;
  final List<ActivityItem> activities;
  final List<PlaceEventItem> placesEvents;
  final List<MediaMention> mediaMentions;
  final List<ProjectItem> projects;
  final List<YouTubeVideo> youtubeVideos;
  final String relationshipStatusContext;
  final Evidence? relationshipEvidence;

  // Rich extensions for Sections 10-33
  final List<PublicStoryStep> publicStory;
  final List<InterestEvolutionYear> interestEvolution;
  final List<ContentDNATopic> contentDNA;
  final List<MentionNetworkItem> mentionNetwork;
  final List<ConflictingInfoItem> conflictingInfo;
  final List<ProfileChangeItem> profileChanges;
  final DataCoverageMetrics coverageMetrics;
  final CommonGroundData? commonGroundWithTaylor;

  const PersonProfile({
    required this.id,
    required this.name,
    required this.handle,
    required this.profession,
    required this.company,
    required this.locationMentioned,
    required this.education,
    required this.publicBio,
    required this.profileImages,
    required this.publicLinks,
    required this.platformBadges,
    required this.identityConfidence,
    required this.identityReason,
    required this.publicSummary,
    required this.skills,
    required this.languages,
    this.hobbies = const [],
    this.likes = const [],
    this.dislikes = const [],
    required this.identityMatrix,
    required this.interests,
    required this.timeline,
    required this.connections,
    required this.overlaps,
    required this.activities,
    required this.placesEvents,
    required this.mediaMentions,
    required this.projects,
    required this.youtubeVideos,
    required this.relationshipStatusContext,
    this.relationshipEvidence,
    this.publicStory = const [],
    this.interestEvolution = const [],
    this.contentDNA = const [],
    this.mentionNetwork = const [],
    this.conflictingInfo = const [],
    this.profileChanges = const [],
    this.coverageMetrics = const DataCoverageMetrics(
      identityCoverage: 0.9,
      careerCoverage: 0.8,
      educationCoverage: 1.0,
      projectsCoverage: 0.7,
      mediaCoverage: 0.6,
      activityCoverage: 0.8,
      totalSourcesCount: 23,
    ),
    this.commonGroundWithTaylor,
  });
}

class AskLinkLensQnA {
  final String id;
  final String question;
  final String answer;
  final String confidence;
  final List<Evidence> evidences;
  final List<String> suggestedQuestions;

  const AskLinkLensQnA({
    required this.id,
    required this.question,
    required this.answer,
    required this.confidence,
    required this.evidences,
    required this.suggestedQuestions,
  });
}

class SavedBoard {
  final String id;
  final String title;
  final String description;
  final int savedPeopleCount;
  final int savedCompaniesCount;
  final int savedVideosCount;
  final int savedArticlesCount;
  final int savedConnectionsCount;
  final List<String> tags;

  const SavedBoard({
    required this.id,
    required this.title,
    required this.description,
    required this.savedPeopleCount,
    required this.savedCompaniesCount,
    required this.savedVideosCount,
    required this.savedArticlesCount,
    required this.savedConnectionsCount,
    required this.tags,
  });
}
