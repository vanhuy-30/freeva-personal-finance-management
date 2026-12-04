import {
  BadRequestException,
  Inject,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import {
  AUDIT_EVENT_REPOSITORY,
  type AuditEventRepository,
  type RecentLookup,
} from './domain/audit-event.repository';
import type { UserAccountSummary } from './domain/user-account-summary';
import {
  USER_LOOKUP_REPOSITORY,
  type UserLookupRepository,
} from './domain/user-lookup.repository';
import type { StaffUserLookupDto } from './dto/staff-user-lookup.dto';

@Injectable()
export class AdminUserLookupService {
  constructor(
    @Inject(USER_LOOKUP_REPOSITORY)
    private readonly users: UserLookupRepository,
    @Inject(AUDIT_EVENT_REPOSITORY)
    private readonly auditEvents: AuditEventRepository,
  ) {}

  async lookup(
    staffActorId: string,
    criteria: StaffUserLookupDto,
  ): Promise<UserAccountSummary | null> {
    const hasUserId = criteria.userId !== undefined;
    const hasEmail = criteria.email !== undefined;
    if (hasUserId === hasEmail) {
      throw new BadRequestException({
        error: {
          code: 'INVALID_USER_LOOKUP',
          message: 'Provide exactly one of userId or email',
        },
      });
    }

    const user = criteria.userId
      ? await this.users.findById(criteria.userId)
      : await this.users.findByEmail(criteria.email!.trim().toLowerCase());

    // Fail closed: do not return PII unless the lookup was audited.
    try {
      await this.auditEvents.recordStaffUserLookup({
        actorId: staffActorId,
        targetId: user?.id ?? null,
        outcome: user ? 'success' : 'failure',
        by: criteria.userId ? 'user_id' : 'email',
      });
    } catch {
      throw new ServiceUnavailableException({
        error: {
          code: 'AUDIT_UNAVAILABLE',
          message: 'The lookup could not be audited',
        },
      });
    }

    return user;
  }

  /** WA-P7-E01: "Tra cứu gần đây của bạn" — when, by what, and whether it matched. */
  recentLookups(staffActorId: string): Promise<RecentLookup[]> {
    return this.auditEvents.recentLookups(staffActorId, RECENT_LOOKUPS);
  }

  async signOutEverywhere(staffActorId: string, userId: string): Promise<void> {
    if (!(await this.users.signOutEverywhere(staffActorId, userId)))
      throw userNotFound();
  }

  async setLocked(
    staffActorId: string,
    userId: string,
    locked: boolean,
  ): Promise<UserAccountSummary> {
    const user = await this.users.setLocked(staffActorId, userId, locked);
    if (!user) throw userNotFound();
    return user;
  }
}

const RECENT_LOOKUPS = 10;

export const userNotFound = () =>
  new NotFoundException({
    error: { code: 'USER_NOT_FOUND', message: 'User account was not found' },
  });
