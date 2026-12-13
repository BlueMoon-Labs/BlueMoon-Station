/datum/holiday/maslenitsa
	name = MASLENITSA

/datum/holiday/maslenitsa/greet()
	return "С Масленицей!"

/datum/holiday/maslenitsa/getStationPrefix()
	return "Масленичный Сектор |"

/datum/holiday/maslenitsa/shouldCelebrate(dd, mm, yy, ww, ddd)
	if(always_celebrate)
		return TRUE
	if(mm != FEBRUARY && mm != MARCH)
		return FALSE
	// SSholidays passes a two-digit year; also accept full years for calendar tests.
	var/year = (yy < 100 ? 2000 + yy : yy) + year_offset
	// Julian computus for Orthodox Easter, converted to a Gregorian day of year.
	var/paschal_moon = (19 * (year % 19) + 15) % 30
	var/sunday_offset = (2 * (year % 4) + 4 * (year % 7) - paschal_moon + 34) % 7
	var/easter_month = round((paschal_moon + sunday_offset + 114) / 31)
	var/easter_day = (paschal_moon + sunday_offset + 114) % 31 + 1
	var/leap_day = IsLeapYear(year) ? 1 : 0
	var/calendar_offset = round(year / 100) - round(year / 400) - 2
	var/easter_day_of_year = (easter_month == MARCH ? 59 : 90) + leap_day + easter_day + calendar_offset
	var/day_of_year = dd + (mm == FEBRUARY ? 31 : 59 + leap_day)
	// Monday through Sunday of Cheese-fare Week: 55 through 49 days before Easter.
	return day_of_year >= easter_day_of_year - 55 && day_of_year <= easter_day_of_year - 49
