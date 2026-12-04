import type { Request } from 'express';

export type StaffPrincipal = {
  id: string;
  sessionId: string;
};

export type StaffRequest = Request & {
  staff: StaffPrincipal;
};
