import { Transform } from 'class-transformer';
import { ArrayMaxSize, ArrayUnique, IsArray, IsBoolean, IsIn, IsOptional, IsString, IsUUID, Length, ValidateIf } from 'class-validator';

const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);
/** Empty English text means "use the Vietnamese". */
const trimOrNull = ({ value }: { value: unknown }) => {
  if (value === null || value === undefined) return null;
  if (typeof value !== 'string') return value;
  const text = value.trim();
  return text === '' ? null : text;
};

export const FAQ_PLACEMENTS = ['app', 'web_support', 'web_home'] as const;
export const FAQ_LOCALES = ['vi', 'en'] as const;

/** WA-P7-E01: one FAQ item as staff save it ("Lưu nháp" / "Lưu và xuất bản"). */
export class SaveFaqItemDto {
  @Transform(trim) @IsString() @Length(1, 200) questionVi!: string;
  @Transform(trim) @IsString() @Length(1, 2000) answerVi!: string;
  @Transform(trimOrNull) @IsOptional() @ValidateIf((_, v) => v !== null) @IsString() @Length(1, 200) questionEn: string | null = null;
  @Transform(trimOrNull) @IsOptional() @ValidateIf((_, v) => v !== null) @IsString() @Length(1, 2000) answerEn: string | null = null;
  @IsBoolean() showInApp!: boolean;
  @IsBoolean() showOnSupport!: boolean;
  @IsBoolean() showOnHome!: boolean;
  @IsBoolean() published!: boolean;
}

/** The whole list in its new order (drag on Nội dung). */
export class ReorderFaqDto {
  @IsArray() @ArrayMaxSize(500) @ArrayUnique() @IsUUID('all', { each: true }) ids!: string[];
}

export class PublicFaqQueryDto {
  @IsIn(FAQ_PLACEMENTS) placement!: (typeof FAQ_PLACEMENTS)[number];
  @IsIn(FAQ_LOCALES) locale: (typeof FAQ_LOCALES)[number] = 'vi';
}
