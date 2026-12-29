-- ====================================================================
-- LINKLENS SUPABASE ROW-LEVEL SECURITY (RLS) POLICIES
-- ====================================================================
-- Protects user private data while allowing public access to verified research graphs.
-- Provider API keys and secret service tokens are NEVER stored in the client.

-- Enable Row-Level Security on User & Saved Tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE saved_people ENABLE ROW LEVEL SECURITY;
ALTER TABLE saved_sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE search_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE research_projects ENABLE ROW LEVEL SECURITY;

-- 1. USERS POLICIES
CREATE POLICY "Users can view their own profile"
    ON users FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
    ON users FOR UPDATE
    USING (auth.uid() = id);

-- 2. SAVED PEOPLE POLICIES
CREATE POLICY "Users can view their own saved people"
    ON saved_people FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can save a person"
    ON saved_people FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their saved people"
    ON saved_people FOR DELETE
    USING (auth.uid() = user_id);

-- 3. SAVED SOURCES POLICIES
CREATE POLICY "Users can view their own saved sources"
    ON saved_sources FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can save a source"
    ON saved_sources FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their saved sources"
    ON saved_sources FOR DELETE
    USING (auth.uid() = user_id);

-- 4. SEARCH HISTORY POLICIES
CREATE POLICY "Users can view their own search history"
    ON search_history FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert into their search history"
    ON search_history FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- 5. NOTIFICATIONS POLICIES
CREATE POLICY "Users can view their own notifications"
    ON notifications FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can update their own notifications"
    ON notifications FOR UPDATE
    USING (auth.uid() = user_id);

-- 6. RESEARCH PROJECTS POLICIES
CREATE POLICY "Users can view their own research workspaces"
    ON research_projects FOR SELECT
    USING (auth.uid() = user_id OR user_id IS NULL);

CREATE POLICY "Users can create research projects"
    ON research_projects FOR INSERT
    WITH CHECK (auth.uid() = user_id OR user_id IS NULL);

CREATE POLICY "Users can delete their own research workspaces"
    ON research_projects FOR DELETE
    USING (auth.uid() = user_id);

-- 7. REPORTS POLICIES
CREATE POLICY "Users can view their submitted reports"
    ON reports FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Anyone can submit a privacy or accuracy report"
    ON reports FOR INSERT
    WITH CHECK (true);

-- 8. PUBLIC EVIDENCE & GRAPH TABLES (Read-only for all authenticated or public clients)
ALTER TABLE people ENABLE ROW LEVEL SECURITY;
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE places ENABLE ROW LEVEL SECURITY;
ALTER TABLE topics ENABLE ROW LEVEL SECURITY;
ALTER TABLE external_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE evidence ENABLE ROW LEVEL SECURITY;
ALTER TABLE claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE connections ENABLE ROW LEVEL SECURITY;
ALTER TABLE timeline_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE interests ENABLE ROW LEVEL SECURITY;
ALTER TABLE content ENABLE ROW LEVEL SECURITY;
ALTER TABLE media ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public read-only access for verified people" ON people FOR SELECT USING (true);
CREATE POLICY "Public read-only access for organizations" ON organizations FOR SELECT USING (true);
CREATE POLICY "Public read-only access for places" ON places FOR SELECT USING (true);
CREATE POLICY "Public read-only access for topics" ON topics FOR SELECT USING (true);
CREATE POLICY "Public read-only access for external accounts" ON external_accounts FOR SELECT USING (true);
CREATE POLICY "Public read-only access for sources" ON sources FOR SELECT USING (visibility = 'public');
CREATE POLICY "Public read-only access for evidence" ON evidence FOR SELECT USING (true);
CREATE POLICY "Public read-only access for claims" ON claims FOR SELECT USING (true);
CREATE POLICY "Public read-only access for connections" ON connections FOR SELECT USING (is_public = true);
CREATE POLICY "Public read-only access for timeline" ON timeline_events FOR SELECT USING (true);
CREATE POLICY "Public read-only access for interests" ON interests FOR SELECT USING (true);
CREATE POLICY "Public read-only access for content" ON content FOR SELECT USING (true);
CREATE POLICY "Public read-only access for media" ON media FOR SELECT USING (true);

-- 9. PRODUCTION MEDIA ASSETS
ALTER TABLE media_assets ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read-only access for public media assets"
    ON media_assets FOR SELECT
    USING (visibility = 'public' AND moderation_status = 'approved');
CREATE POLICY "Users can create media assets"
    ON media_assets FOR INSERT
    WITH CHECK (true);

-- 10. RESEARCH SNAPSHOTS
ALTER TABLE research_snapshots ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Read access for research snapshots"
    ON research_snapshots FOR SELECT
    USING (true);

-- 11. PRIVACY REQUESTS
ALTER TABLE privacy_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own privacy requests"
    ON privacy_requests FOR SELECT
    USING (auth.uid() = user_id);
CREATE POLICY "Anyone can submit a privacy request"
    ON privacy_requests FOR INSERT
    WITH CHECK (true);

-- 12. COMPATIBILITY PROFILES
ALTER TABLE compatibility_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own compatibility profile"
    ON compatibility_profiles FOR SELECT
    USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own compatibility profile"
    ON compatibility_profiles FOR INSERT
    WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their own compatibility profile"
    ON compatibility_profiles FOR UPDATE
    USING (auth.uid() = user_id);

-- 13. USER PROVIDER CONNECTIONS
ALTER TABLE user_provider_connections ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their provider connections"
    ON user_provider_connections FOR SELECT
    USING (auth.uid() = user_id);
CREATE POLICY "Users can manage their provider connections"
    ON user_provider_connections FOR ALL
    USING (auth.uid() = user_id);

-- 14. USAGE LIMITS & COUNTERS
ALTER TABLE usage_limits ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read access for usage limits"
    ON usage_limits FOR SELECT
    USING (true);

ALTER TABLE usage_counters ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own usage counters"
    ON usage_counters FOR SELECT
    USING (auth.uid() = user_id);

-- 15. FEATURE FLAGS
ALTER TABLE feature_flags ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read access for feature flags"
    ON feature_flags FOR SELECT
    USING (true);

-- 16. SEARCH DOCUMENTS & SOURCE VERSIONS
ALTER TABLE search_documents ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read access for search documents"
    ON search_documents FOR SELECT
    USING (true);

ALTER TABLE source_versions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read access for source versions"
    ON source_versions FOR SELECT
    USING (true);

-- 17. AUDIT LOGS & PROVENANCE LOGS
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own audit logs"
    ON audit_logs FOR SELECT
    USING (auth.uid() = user_id);

ALTER TABLE data_processing_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Read access for provenance data processing logs"
    ON data_processing_logs FOR SELECT
    USING (true);

-- 18. ENTITY RESOLUTION & MERGE
ALTER TABLE entity_resolution_candidates ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Read access for resolution candidates"
    ON entity_resolution_candidates FOR SELECT
    USING (true);

ALTER TABLE entity_resolution_signals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Read access for resolution signals"
    ON entity_resolution_signals FOR SELECT
    USING (true);

ALTER TABLE entity_merge_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public transparency read access for entity merge events"
    ON entity_merge_events FOR SELECT
    USING (true);

