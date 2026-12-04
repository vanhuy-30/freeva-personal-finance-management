import { Type } from 'class-transformer';
import { IsIn, IsInt, IsOptional, IsString, Matches, Max, MaxLength, Min } from 'class-validator';

export const AUDIT_ACTOR_TYPES = ['staff', 'user', 'system'] as const;
export const AUDIT_DAYS = [1, 7, 30, 90] as const;

/** WA-P7-E01: filters on Nhật ký. */
export class AuditEventQueryDto {
  @IsOptional() @IsIn(AUDIT_ACTOR_TYPES) actorType?: (typeof AUDIT_ACTOR_TYPES)[number];
  @IsOptional() @Matches(/^[a-z_]+(\.[a-z_]+)*$/) action?: string;
  /** "Tìm theo mã hoặc khoá": a full id matches actor or target; other text matches part of the event key. */
  @IsOptional() @IsString() @MaxLength(100) q?: string;
  @Type(() => Number) @IsIn(AUDIT_DAYS) days: number = 7;
  @Type(() => Number) @IsInt() @Min(1) @Max(100_000) page = 1;
  @Type(() => Number) @IsInt() @Min(1) @Max(500) pageSize = 50;
}
