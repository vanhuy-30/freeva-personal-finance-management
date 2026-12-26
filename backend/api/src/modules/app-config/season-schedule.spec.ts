import { parseConfigValue } from './domain/app-config';
import { CONFIG_DEFINITIONS } from './domain/app-config-registry';
import { checkSeasonSchedule, DEFAULT_SEASON_SCHEDULE } from './domain/season-schedule';

describe('MOB-P6-027 season schedule', () => {
  it('ships a default that passes its own rules', () => {
    expect(parseConfigValue(CONFIG_DEFINITIONS['season.schedule'], [...DEFAULT_SEASON_SCHEDULE])).toEqual([...DEFAULT_SEASON_SCHEDULE]);
    expect(checkSeasonSchedule(DEFAULT_SEASON_SCHEDULE)).toBeNull();
  });

  it('accepts an empty list: decorations are off for everyone', () => {
    expect(parseConfigValue(CONFIG_DEFINITIONS['season.schedule'], [])).toEqual([]);
    expect(checkSeasonSchedule([])).toBeNull();
  });

  it.each([
    ['not a date', ['soon: tet']],
    ['a day that does not exist', ['2027-02-27 2027-02-30 2027-02-28: tet']],
    ['main day outside the period', ['2027-01-27 2027-02-15 2027-02-16: tet']],
    ['last day before the first', ['2027-02-15 2027-01-27 2027-02-06: tet']],
    ['two periods on one day', ['2027-01-27 2027-02-15 2027-02-06: tet', '2027-02-15 2027-02-20 2027-02-16: national']],
  ])('refuses %s', (_, rows) => {
    expect(checkSeasonSchedule(rows)).toContain('season.schedule');
  });
});
