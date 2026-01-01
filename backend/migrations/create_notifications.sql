-- ================================================================
-- Notification System - Database Migration
-- ================================================================

BEGIN;

-- Create notifications table
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR NOT NULL,
    type VARCHAR NOT NULL,  -- 'session_complete', 'achievement', 'tip', 'reminder'
    title VARCHAR NOT NULL,
    message TEXT NOT NULL,
    icon VARCHAR,  -- emoji or icon name
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    metadata JSONB  -- extra data like session_id, score, etc.
);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);

COMMIT;
