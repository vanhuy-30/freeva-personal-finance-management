import { Body, Controller, Get, Header, Param, Put, Req, UseFilters, UseGuards } from '@nestjs/common';
import { AllowWhenPaused } from '../auth/allow-when-paused';
import { AuthExceptionFilter } from '../auth/auth-exception.filter';
import { AuthGuard, type AuthRequest } from '../auth/auth.guard';
import { ConsentService } from './consent.service';
import { GrantConsentDto, PurposeParamDto, SetConsentDto } from './consent.dto';

/** BE-P6-005: consent per purpose. Reachable while paused: it is how the person allows processing again. */
@Controller('v1/consents')
@AllowWhenPaused()
@UseGuards(AuthGuard)
@UseFilters(AuthExceptionFilter)
export class ConsentController {
  constructor(private readonly consents: ConsentService) {}

  @Get()
  @Header('Cache-Control', 'no-store')
  get(@Req() request: AuthRequest) {
    return this.consents.get(request.session.userId);
  }

  @Put()
  @Header('Cache-Control', 'no-store')
  grant(@Req() request: AuthRequest, @Body() body: GrantConsentDto) {
    return this.consents.grant(request.session.userId, body);
  }

  @Put(':purpose')
  @Header('Cache-Control', 'no-store')
  set(@Req() request: AuthRequest, @Param() params: PurposeParamDto, @Body() body: SetConsentDto) {
    return this.consents.set(request.session.userId, params.purpose, body.granted);
  }
}
