export const AUDIT_EVENT_REPOSITORY = Symbol('AUDIT_EVENT_REPOSITORY');

export type LookupCriterion = 'email' | 'user_id';

export type StaffUserLookupAudit = {
  actorId: string;
  targetId: string | null;
  outcome: 'success' | 'failure';
  /** Kept in targetType so "Tra cứu gần đây" can say what was searched; never the value. */
  by: LookupCriterion;
};

export type RecentLookup = {
  occurredAt: Date;
  /** Null for lookups recorded before WA-P7-E01. */
  by: LookupCriterion | null;
  found: boolean;
};

export interface AuditEventRepository {
  recordStaffUserLookup(event: StaffUserLookupAudit): Promise<void>;
  recentLookups(actorId: string, limit: number): Promise<RecentLookup[]>;
}
