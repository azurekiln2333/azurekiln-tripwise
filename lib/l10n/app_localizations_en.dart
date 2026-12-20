// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tripDetailTabAttractions => 'Attractions';

  @override
  String get tripAttractionsEmptyTitle => 'No attractions scheduled';

  @override
  String get tripAttractionsEmptyMessage =>
      'Add an attraction, then schedule it on a day in the itinerary.';

  @override
  String get tripAttractionsName => 'Attraction name';

  @override
  String get tripAttractionsNameRequired => 'Enter an attraction name';

  @override
  String get tripAttractionsUnscheduled => 'Not scheduled yet';

  @override
  String get tripAttractionsEdit => 'Edit attraction';

  @override
  String get tripAttractionsAddManually => 'Add manually';

  @override
  String get tripAttractionsSchedule => 'Schedule visit';

  @override
  String get tripAttractionsChooseDay => 'Choose visit date';

  @override
  String get tripAttractionsReuseTitle => 'Shared attraction';

  @override
  String tripAttractionsReuseMessage(Object name) {
    return 'This map place is already saved as $name. Reuse it in this trip? Changes to its place details will appear in both trips.';
  }

  @override
  String get tripAttractionsRemove => 'Remove from this trip';

  @override
  String tripAttractionsRemoveConfirm(Object name) {
    return 'Remove $name from this trip? Scheduled visits will not be affected.';
  }

  @override
  String get routeDepartureDate => 'Departure date';

  @override
  String get routeArrivalDate => 'Arrival date';

  @override
  String get routeTransportInProgress => 'In transit · 00:00 - 24:00';

  @override
  String get routeChooseDate => 'Choose date';

  @override
  String get routeInvalidTransportTime => 'Enter a valid time in HH:mm format';

  @override
  String get routeArrivalBeforeDeparture =>
      'Arrival cannot be before departure. Check the arrival date and time.';

  @override
  String get appTitle => 'Tripwise';

  @override
  String get homeTab => 'Home';

  @override
  String get tripsTab => 'Trips';

  @override
  String get discoverTab => 'Discover';

  @override
  String get profileTab => 'Profile';

  @override
  String get tripEditTitle => 'Edit trip';

  @override
  String get tripCreateTitle => 'New trip';

  @override
  String get tripNameLabel => 'Trip name';

  @override
  String get tripNameHint => 'For example, a slow trip around Dali Erhai';

  @override
  String get destinationLabel => 'Destination';

  @override
  String get destinationHint =>
      'Enter a destination or choose from the directory';

  @override
  String get departureDateLabel => 'Departure date';

  @override
  String get returnDateLabel => 'Return date';

  @override
  String tripDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return '$_temp0';
  }

  @override
  String get optionalNoteLabel => 'Note (optional)';

  @override
  String get tripNoteHint => 'Budget, companions, reminders...';

  @override
  String get optionalBudgetLabel => 'Budget (optional)';

  @override
  String get tripBudgetHint => 'Compare with expenses on the trip page';

  @override
  String get tripMembersLabel => 'Companions (optional)';

  @override
  String get memberNameHint => 'Enter a name to add';

  @override
  String get addMemberTooltip => 'Add companion';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get createTrip => 'Create trip';

  @override
  String get tripNameDestinationRequired => 'Enter a trip name and destination';

  @override
  String get returnDateBeforeDeparture =>
      'The return date cannot be before the departure date';

  @override
  String get budgetMustBePositive => 'Enter a budget greater than zero';

  @override
  String get routeInvalidTicketPrice =>
      'Enter a valid non-negative ticket price';

  @override
  String get routeChooseTripPlace => 'Choose a shared place';

  @override
  String get routeCouldNotAddPhoto => 'Could not add photos';

  @override
  String routeTicketPhotosCount(int count, int max) {
    return 'Ticket photos $count/$max';
  }

  @override
  String get routeAddPhoto => 'Add photos';

  @override
  String get routeNoPhotos => 'No photos added';

  @override
  String get routeRemovePhoto => 'Remove photo';

  @override
  String get routePointType => 'Route item type';

  @override
  String get routeTypeLocation => 'Place';

  @override
  String get routeTypeSightseeing => 'Sightseeing';

  @override
  String get routeTypeTransport => 'Transport mode';

  @override
  String get routeTypeTransportShort => 'Transport';

  @override
  String get routeTypeAccommodation => 'Accommodation name';

  @override
  String get routeTypeAccommodationShort => 'Stay';

  @override
  String get routeTypeFood => 'Food';

  @override
  String get routeTypeShopping => 'Shopping';

  @override
  String get routeTypeFreeTime => 'Free time';

  @override
  String get routeTypeActivity => 'Attraction or activity name';

  @override
  String get routeTransportHint =>
      'For example, train, airport shuttle, or metro';

  @override
  String get routeAccommodationHint => 'For example, hotel or guesthouse name';

  @override
  String get routeLocationHint =>
      'For example, school, station, or meeting point';

  @override
  String get routeActivityHint =>
      'For example, school, Hangzhou East Station, or West Lake';

  @override
  String get routeLocationTagLabel => 'Place type';

  @override
  String get routeLocationTagUnset => 'Not set';

  @override
  String get locationTagHighSpeedRail => 'High-speed rail station';

  @override
  String get locationTagRailStation => 'Train station';

  @override
  String get locationTagMetroStation => 'Metro station';

  @override
  String get locationTagAirport => 'Airport';

  @override
  String get locationTagBusStop => 'Bus stop';

  @override
  String get locationTagCoachStation => 'Coach station';

  @override
  String get locationTagFerryTerminal => 'Ferry terminal';

  @override
  String get locationTagOther => 'Other';

  @override
  String get routeAddressOptional => 'Address (optional)';

  @override
  String get routeLegSection => 'Route segment';

  @override
  String get routeStartLabel => 'From';

  @override
  String get routeStartHint => 'For example, school';

  @override
  String get routeEndLabel => 'To';

  @override
  String get routeEndHint => 'For example, train station';

  @override
  String get routeScheduleSection => 'Service and time';

  @override
  String get routeVehicleNumberOptional =>
      'Train / route / license plate (optional)';

  @override
  String get routeVehicleNumberHint => 'For example, G103 or Metro Line 2';

  @override
  String get routeDepartureTime => 'Departure time';

  @override
  String get routeArrivalTime => 'Arrival time';

  @override
  String get routeStaySection => 'Stay details';

  @override
  String get routeStayAddress => 'Stay address / area';

  @override
  String get routeCheckInTime => 'Check-in time';

  @override
  String get routeCheckOutTime => 'Check-out time';

  @override
  String get routeTimeOptional => 'Time (optional)';

  @override
  String get routeTicketInfoSection => 'Ticket details';

  @override
  String get routeTicketPriceOptional => 'Price (optional)';

  @override
  String get routeTicketPriceInvalid => 'Enter a valid non-negative price';

  @override
  String get routeCurrencyLabel => 'Currency';

  @override
  String get routeTransitDescriptionOptional => 'Transit notes (optional)';

  @override
  String get routeDescriptionOptional => 'Description (optional)';

  @override
  String get routeTransitDescriptionHint =>
      'For example, arrive 20 minutes early and meet at the south plaza';

  @override
  String get routeDescriptionHint =>
      'Highlights, reservation notes, or stay details';

  @override
  String get routeOtherNoteOptional => 'Other notes (optional)';

  @override
  String get routeLegacyTransitMode => 'Legacy transfer mode';

  @override
  String get routeLegacyTransitNote => 'Legacy transfer notes';

  @override
  String get routeSelectValidity => 'Select validity dates';

  @override
  String routeValidityFrom(Object date) {
    return 'From $date';
  }

  @override
  String routeValidityUntil(Object date) {
    return 'Through $date';
  }

  @override
  String get routeTicketValidityOptional => 'Ticket validity (optional)';

  @override
  String get routeClearValidity => 'Clear validity dates';

  @override
  String get routeChooseTicketValidity => 'Select ticket validity';

  @override
  String get commonConfirm => 'Done';

  @override
  String get routeSelectSavedPlace => 'Choose a saved place';

  @override
  String get routeChooseTime => 'Choose time';

  @override
  String routeCheckInSummary(Object time) {
    return 'Check-in $time';
  }

  @override
  String routeCheckOutSummary(Object time) {
    return 'Check-out $time';
  }

  @override
  String routeTicketPriceSummary(Object currency, Object price) {
    return 'Ticket $currency $price';
  }

  @override
  String routeValidityRangeSummary(Object start, Object end) {
    return 'Valid $start - $end';
  }

  @override
  String routeValidityFromSummary(Object date) {
    return 'Valid from $date';
  }

  @override
  String routeValidityUntilSummary(Object date) {
    return 'Valid through $date';
  }

  @override
  String routeTicketPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# ticket photos',
      one: '# ticket photo',
    );
    return '$_temp0';
  }

  @override
  String routeDayTitle(int day) {
    return 'Day $day route';
  }

  @override
  String get commonSave => 'Save';

  @override
  String get routeEditorDescription =>
      'Add attractions, transport, or stays as route stops. Drag cards to reorder them.';

  @override
  String get routeAddAttraction => 'Add attraction';

  @override
  String get routeAddLocation => 'Add place';

  @override
  String get routeReusePlace => 'Reuse a shared place';

  @override
  String get routeAddTransport => 'Add transport';

  @override
  String get routeAddAccommodation => 'Add stay';

  @override
  String get routeEmptyDay => 'No stops planned for this day';

  @override
  String get commonUnnamed => 'Untitled';

  @override
  String get routeReferencedPlace => 'References a shared place';

  @override
  String get routeDeleteStop => 'Delete route stop';

  @override
  String get homeGreetingLate => 'It\'s late';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingNoon => 'Good afternoon';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeExplorePrompt => 'Ready for your next adventure?';

  @override
  String homeDepartureCountdown(Object tripTitle, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '# days until $tripTitle',
      one: '# day until $tripTitle',
    );
    return '$_temp0';
  }

  @override
  String homeTripOngoing(Object tripTitle) {
    return '$tripTitle is in progress';
  }

  @override
  String get homeCurrentTrip => 'Current trip';

  @override
  String get homeSearchHint => 'Search destinations, sights, or trips';

  @override
  String get homeUpcomingTrips => 'Upcoming trips';

  @override
  String get homeAllTrips => 'All trips';

  @override
  String get homeNoUpcomingTrip => 'No upcoming trips';

  @override
  String get homeCreateOrPlanSubtitle =>
      'Create a trip or let the assistant plan one';

  @override
  String get homeCreateTrip => 'Create trip';

  @override
  String get homeTodayOverview => 'Today at a glance';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homePackingNeedsTrip =>
      'Create a trip before preparing your packing list';

  @override
  String get homeTravelTips => 'Travel tips';

  @override
  String get homeNextTip => 'Another tip';

  @override
  String get homeTravelAgent => 'Travel assistant';

  @override
  String get homeAgentBannerMessage =>
      'Tell the assistant your destination to create an itinerary and packing list';

  @override
  String homeTripDuration(Object destination, int days, int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '# nights',
      one: '# night',
    );
    return '$destination · $_temp0, $_temp1';
  }

  @override
  String homeTripChecklist(
    int doneActivities,
    int totalActivities,
    int pendingTodos,
    int packedItems,
    int totalPackingItems,
  ) {
    return 'Itinerary $doneActivities/$totalActivities · $pendingTodos to-dos · Packing $packedItems/$totalPackingItems';
  }

  @override
  String get homeOpenTrip => 'Open';

  @override
  String get homeTodayAction => 'Today\'s actions';

  @override
  String get homeTodayActionSetupHint =>
      'Create a trip to see its activities and to-dos here.';

  @override
  String homeActivityActionWithTime(Object time, Object title) {
    return '$time · $title';
  }

  @override
  String homeTodoAction(Object title) {
    return 'To-do · $title';
  }

  @override
  String homePackingAction(Object name) {
    return 'Packing · $name';
  }

  @override
  String homePreparationAction(Object title) {
    return 'Prepare · $title';
  }

  @override
  String homeTodayActionForTrip(Object tripTitle) {
    return 'Today\'s actions · $tripTitle';
  }

  @override
  String homeNextActionForTrip(Object tripTitle) {
    return 'Next actions · $tripTitle';
  }

  @override
  String get homeNoPendingToday => 'Nothing left for today. Enjoy your trip.';

  @override
  String get homeNextActionReady =>
      'You\'re all set. Open the trip to fine-tune your plans.';

  @override
  String get homeNoTripValue => '—';

  @override
  String homeDaysUntilDeparture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return '$_temp0';
  }

  @override
  String get homeNoTripLabel => 'No trips';

  @override
  String get homeUntilNextDeparture => 'Until next departure';

  @override
  String homeTodoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# items',
      one: '# item',
    );
    return '$_temp0';
  }

  @override
  String get homeTodoItems => 'To-dos';

  @override
  String get homePackingList => 'Packing list';

  @override
  String homeSearchResults(Object query) {
    return 'Search results for \"$query\"';
  }

  @override
  String homeSearchTripCount(int count) {
    return 'Trips ($count)';
  }

  @override
  String get homeSearchNoTrips => 'No matching trips';

  @override
  String homeSearchDestinationCount(int count) {
    return 'Destinations ($count)';
  }

  @override
  String get homeSearchNoDestinations => 'No matching destinations';

  @override
  String homeSearchDestinationSubtitle(Object region, int days) {
    return '$region · $days-day suggested itinerary';
  }

  @override
  String get homeTipOneTitle => 'Start each day in a nearby neighborhood';

  @override
  String get homeTipOneMessage =>
      'Exploring on foot often brings more surprises than checking off sights.';

  @override
  String get homeTipTwoTitle => 'Leave room in your itinerary for surprises';

  @override
  String get homeTipTwoMessage =>
      'Plan only 2–3 highlights a day and leave the rest to discovery.';

  @override
  String get homeTipThreeTitle => 'See a landmark at sunrise and sunset';

  @override
  String get homeTipThreeMessage =>
      'The light is best and the crowds are smallest.';

  @override
  String get homeTipFourTitle => 'Pack with the three-layer method';

  @override
  String get homeTipFourMessage =>
      'Keep everyday items, spares, and valuables in separate layers to spend less time searching.';

  @override
  String get homeTipFiveTitle => 'Have breakfast at a local market';

  @override
  String get homeTipFiveMessage =>
      'It\'s often more authentic and affordable than restaurants near attractions.';

  @override
  String get homeTipSixTitle => 'Keep booking confirmation emails together';

  @override
  String get homeTipSixMessage =>
      'The bookings page keeps them all in one place.';

  @override
  String get tripsTitle => 'My trips';

  @override
  String get tripsTemplates => 'Trip templates';

  @override
  String get tripsNoTemplates =>
      'No templates yet. Save one from a trip card\'s menu.';

  @override
  String tripsTemplateSubtitle(Object destination, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return '$destination · $_temp0';
  }

  @override
  String get tripsDeleteTemplate => 'Delete template';

  @override
  String get tripsSaveAsTemplate => 'Save as template';

  @override
  String get tripsTemplateNameHint => 'For example: Weekend city walk';

  @override
  String tripsTemplateSaved(Object name) {
    return 'Template \"$name\" saved';
  }

  @override
  String get tripsOpenCalendar => 'Open calendar';

  @override
  String get tripsEmptyTitle => 'No trips yet';

  @override
  String get tripsEmptyMessage =>
      'Start planning a trip or let the assistant create one for you.';

  @override
  String get tripsNewTrip => 'New trip';

  @override
  String get tripsAiCreate => 'Generate with AI';

  @override
  String get tripsManualCreate => 'Create manually';

  @override
  String get tripsMovedToRecycleBin => 'Trip moved to Recycle Bin';

  @override
  String get tripsRecycleSaveFailed =>
      'Could not save to Recycle Bin. The trip was kept.';

  @override
  String get tripsUpcoming => 'Upcoming';

  @override
  String get tripsHistory => 'Past trips';

  @override
  String get tripsActions => 'Trip options';

  @override
  String get tripsDuplicate => 'Duplicate trip';

  @override
  String tripsProgress(int done, int total) {
    return 'Itinerary progress $done/$total';
  }

  @override
  String get tripsBackToList => 'Back to list';

  @override
  String get tripsCalendarTitle => 'Trip calendar';

  @override
  String get tripsReturnToday => 'Go to today';

  @override
  String get tripsCalendarEmptyTitle => 'Nothing planned for this day';

  @override
  String get tripsCalendarEmptyMessage =>
      'Choose another date or add an item from trip details.';

  @override
  String get discoverTitle => 'Discover destinations';

  @override
  String get discoverSearchHint =>
      'Search destinations, regions, or activities';

  @override
  String get discoverNoMatchesTitle => 'No matching destinations';

  @override
  String get discoverNoMatchesMessage =>
      'Try another keyword or clear the filters.';

  @override
  String get discoverFavorite => 'Add to favorites';

  @override
  String get discoverUnfavorite => 'Remove from favorites';

  @override
  String discoverSuggestedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#-day suggested itinerary',
      one: '#-day suggested itinerary',
    );
    return '$_temp0';
  }

  @override
  String get destinationMissingTitle => 'Destination not found';

  @override
  String get destinationMissingMessage =>
      'This content may have changed. Return to Discover and open it again.';

  @override
  String get destinationFavorite => 'Add to favorites';

  @override
  String get destinationUnfavorite => 'Remove from favorites';

  @override
  String get destinationBestSeason => 'Best season';

  @override
  String get destinationSuggestedDuration => 'Suggested duration';

  @override
  String destinationSuggestedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return '$_temp0';
  }

  @override
  String get destinationHighlights => 'Highlights';

  @override
  String get destinationMustEat => 'Must-try food';

  @override
  String get destinationPracticalTips => 'Practical tips';

  @override
  String get destinationReferencePlan => 'Suggested itinerary';

  @override
  String destinationDayNumber(int day) {
    return '$day';
  }

  @override
  String get destinationCreateFromPlan => 'Create my trip from this itinerary';

  @override
  String get loginTagline => 'Sign in to sync your trips and favorites';

  @override
  String get loginHuaweiOneTap => 'Sign in with Huawei ID';

  @override
  String get loginOrRegularAccount => 'Or use an account';

  @override
  String get loginAction => 'Sign in';

  @override
  String get loginRegisterAction => 'Create account';

  @override
  String get loginAccountLabel => 'Account';

  @override
  String get loginAccountHint => 'Phone number or email';

  @override
  String get loginNicknameLabel => 'Nickname';

  @override
  String get loginNicknameHint => 'Name shown in the app';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginConfirmPasswordLabel => 'Confirm password';

  @override
  String get loginPasswordMismatch => 'The passwords do not match';

  @override
  String get loginBackendOffline =>
      'Tripwise Cloud is unavailable. Accounts are stored on this device';

  @override
  String get loginBackendLocal => 'Connected to Tripwise Cloud';

  @override
  String get loginBackendGateway =>
      'Connected to Tripwise Cloud through the azurekiln-oauth2 gateway';

  @override
  String get loginBackendChecking => 'Checking cloud service…';

  @override
  String get loginAccountRequired => 'Enter an account';

  @override
  String get loginAccountInvalid => 'Enter a valid phone number or email';

  @override
  String get loginNicknameRequired => 'Enter a nickname';

  @override
  String get loginNicknameTooLong => 'Nickname must be 20 characters or fewer';

  @override
  String get loginPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get loginRegistrationFailed => 'Registration failed. Try again later';

  @override
  String get loginRegistrationSucceededAutoLoginFailed =>
      'Account created, but automatic sign-in failed. Please sign in';

  @override
  String get loginAccountAlreadyRegistered =>
      'This account is already registered. Please sign in';

  @override
  String get loginInvalidCredentials => 'Incorrect account or password';

  @override
  String get loginHuaweiAuthorizationIncomplete =>
      'Huawei authorization was not completed';

  @override
  String get loginHuaweiHarmonyOnly =>
      'Huawei sign-in is only available on HarmonyOS devices';

  @override
  String get loginCloudUnavailable =>
      'Cloud service is unavailable. Try again later';

  @override
  String get loginHuaweiLoginFailed => 'Huawei sign-in failed';

  @override
  String get loginServiceResponseInvalid =>
      'The service returned an invalid response. Try again later';

  @override
  String get profileLoginManaged => 'Sign in to manage your trips';

  @override
  String get profileLoginSubtitle => 'Sign in with Huawei ID';

  @override
  String get profileSettingsSubtitle =>
      'About, feedback, and data import or export';

  @override
  String get profileClearDataTitle => 'Clear data';

  @override
  String get profileClearDataContent =>
      'This permanently deletes all trips, shared places, trip templates, favorites, and their local images. Your passport, earned XP, stamps, personal kits, account, and recycle bin are kept. Continue?';

  @override
  String get profileClearDataAction => 'Clear';

  @override
  String get profileDataCleared => 'Local trip data cleared';

  @override
  String get profileStatVisitedDestinations => 'Destinations visited';

  @override
  String get profileStatOpenTodos => 'Open to-dos';

  @override
  String get profileStatFavoriteDestinations => 'Favorite destinations';

  @override
  String get profileFootprints => 'Travel history';

  @override
  String profileDaysVisited(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Traveled for # days',
      one: 'Traveled for # day',
    );
    return '$_temp0';
  }

  @override
  String get profileDaysFromCompletedTrips =>
      'Completed trips count toward your travel days';

  @override
  String profileTripsThisYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# trips completed this year',
      one: '# trip completed this year',
    );
    return '$_temp0';
  }

  @override
  String profileFavoriteDestination(Object name) {
    return 'Favorite destination: $name';
  }

  @override
  String profileTotalSpent(Object amount) {
    return 'Total spent: $amount';
  }

  @override
  String get profileFavorites => 'My favorites';

  @override
  String get profileSettingsAndData => 'Settings and data';

  @override
  String get profileAccountChannel => 'Account channel';

  @override
  String get profileAccountCloud =>
      'Tripwise Cloud through the azurekiln-oauth2 gateway';

  @override
  String get profileAccountLocal =>
      'On-device account (not connected to the cloud)';

  @override
  String get profileAccountAuto =>
      'Cloud or on-device sign-in is selected automatically';

  @override
  String get profileXiaoyiIntegration => 'Xiaoyi assistant integration';

  @override
  String get profileChecking => 'Checking…';

  @override
  String get profileAgentAvailable =>
      'Available. Launch it from the assistant page';

  @override
  String get profileAgentUnsupported =>
      'agentId is missing or this device is unsupported';

  @override
  String get profileRecheck => 'Check again';

  @override
  String get profileDataStorage => 'Data storage';

  @override
  String get profileStoragePersisted =>
      'Stored locally and kept between launches';

  @override
  String get profileStorageMemory =>
      'In-memory mode (persisted automatically on HarmonyOS devices)';

  @override
  String get profileClearTripsAndFavorites => 'Clear local trip data';

  @override
  String get profileLogoutConfirmTitle => 'Sign out';

  @override
  String get profileLogoutConfirmContent =>
      'Sign in again to view your profile. Your trip data will remain on this device';

  @override
  String get profileLogoutAction => 'Sign out';

  @override
  String get settingsPageTitle => 'Settings';

  @override
  String get settingsExportSensitiveTitle => 'Export sensitive data';

  @override
  String settingsSensitiveBackupWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# travel documents or emergency contacts',
      one: '# travel document or emergency contact',
    );
    return 'The backup includes $_temp0. Store it securely. Continue?';
  }

  @override
  String get settingsContinueExport => 'Continue export';

  @override
  String get settingsExportDataTitle => 'Export data';

  @override
  String get settingsCopiedJsonBackup =>
      'Data copied. Paste it into a backup file';

  @override
  String get settingsCopyJson => 'Copy JSON';

  @override
  String get commonDone => 'Done';

  @override
  String get settingsArchiveExported => 'Full ZIP backup exported';

  @override
  String get settingsImportArchiveTitle => 'Import full backup';

  @override
  String get settingsImportArchiveWarning =>
      'Importing replaces all current trips, templates, and favorites, and restores backup photos';

  @override
  String get settingsConfirmImport => 'Confirm import';

  @override
  String get settingsArchiveImported => 'Full backup imported';

  @override
  String get settingsImportDataTitle => 'Import data';

  @override
  String get settingsPasteJsonBackup => 'Paste previously exported JSON';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get settingsValidateAndImport => 'Validate and import';

  @override
  String get settingsImportSucceeded => 'Data imported';

  @override
  String get settingsImportShareBundleTitle => 'Import trip bundle';

  @override
  String get settingsPasteTripShareBundle => 'Paste trip bundle JSON';

  @override
  String get commonValidate => 'Validate';

  @override
  String get settingsInvalidShareBundle =>
      'The trip bundle is invalid or corrupted';

  @override
  String get settingsConfirmImportTrip => 'Confirm trip import';

  @override
  String settingsImportBundleConfirmation(Object title, Object destination) {
    return '“$title” for $destination will be added as a new trip. Existing trips will not be replaced.';
  }

  @override
  String get settingsImportBundleSensitiveWarning =>
      'This bundle also contains travel documents or emergency contacts. Verify that you trust its source.';

  @override
  String get settingsShareBundleImported => 'Trip bundle imported';

  @override
  String get settingsFeedbackTitle => 'Feedback';

  @override
  String get settingsFeedbackHint =>
      'Tell us about a problem or feature you would like';

  @override
  String get settingsCopyFeedback => 'Copy feedback';

  @override
  String get settingsFeedbackCopied =>
      'Feedback copied. Paste it into your feedback channel';

  @override
  String get settingsAboutDescription => 'Plan, record, and share every trip';

  @override
  String get settingsAboutDataDescription =>
      'Your data is stored on this device by default. Back it up or restore it in Settings';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsAboutApp => 'About Tripwise';

  @override
  String get settingsLocalReminderTitle => 'Local reminder status';

  @override
  String get settingsRemindersEnabled =>
      'In-app due-date and overdue reminders are shown';

  @override
  String get settingsRemindersDisabled => 'In-app reminder hints are off';

  @override
  String get settingsSectionDataManagement => 'Data management';

  @override
  String get settingsExportJsonTitle => 'Export data';

  @override
  String settingsExportJsonSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# trips · JSON backup',
      one: '# trip · JSON backup',
    );
    return '$_temp0';
  }

  @override
  String get settingsExportZipTitle => 'Export ZIP backup';

  @override
  String get settingsExportZipSubtitle => 'Includes trip data and added photos';

  @override
  String get settingsImportJsonTitle => 'Import data';

  @override
  String get settingsImportJsonSubtitle =>
      'Paste a JSON backup to restore trips and favorites';

  @override
  String get settingsImportZipTitle => 'Import ZIP backup';

  @override
  String get settingsImportZipSubtitle => 'Restore full trip data and photos';

  @override
  String get settingsImportShareTitle => 'Import trip bundle';

  @override
  String get settingsImportShareSubtitle =>
      'Validate and add one trip without replacing existing data';

  @override
  String get settingsLocalStorageTitle => 'Local storage';

  @override
  String get settingsStorageSaved => 'Saved in the device sandbox';

  @override
  String get settingsStorageMemory => 'Currently using in-memory storage';

  @override
  String get agentWelcome =>
      'Tell me your destination, trip length, or preferences and I will help plan your itinerary. Save the result to My Trips with one tap.';

  @override
  String get agentDefaultPrompt => 'Help me plan a trip';

  @override
  String get agentNativeUnavailable =>
      'Xiaoyi’s native assistant is not configured on this device';

  @override
  String agentPackingGenerated(Object template) {
    return 'Packing list for “$template” created. View it in trip details';
  }

  @override
  String get agentGenericTemplate => 'General';

  @override
  String get agentPreparationGenerated =>
      'Departure checklist created. View it in the Preparation tab in trip details';

  @override
  String get agentPaceComfortable => 'Itinerary adjusted to a relaxed pace';

  @override
  String get agentPaceCompact => 'Itinerary adjusted to a packed pace';

  @override
  String get agentPageTitle => 'Smart itinerary planner';

  @override
  String get agentLaunchXiaoyiTooltip => 'Launch Xiaoyi';

  @override
  String get agentClearConversationTooltip => 'Clear conversation';

  @override
  String get agentNativeConnected => 'Connected to Xiaoyi’s native assistant';

  @override
  String get agentLocalMode => 'Local knowledge mode';

  @override
  String get agentAiChecking => 'Checking model service';

  @override
  String agentAiConnected(Object model) {
    return 'Model service: $model';
  }

  @override
  String get agentAiRequestFailed =>
      'Model request failed. Check the service and try again.';

  @override
  String agentAiItineraryIntro(Object destination, Object title) {
    return 'Model-generated itinerary for $destination: $title';
  }

  @override
  String get agentAiItineraryDisclaimer =>
      'Suggested route. Verify locations and opening information before travel.';

  @override
  String get agentInputHint => 'Tell us about your travel plans';

  @override
  String get agentSendMessage => 'Send message';

  @override
  String get agentPromptKyoto => 'Plan four days in Kyoto (京都)';

  @override
  String get agentPromptDaliPacking =>
      'What should I pack for five days in Dali (大理)?';

  @override
  String get agentPromptIcelandSeason =>
      'When is the best time to visit Iceland (冰岛环岛)?';

  @override
  String get agentPromptAutumnDestinations => 'Suggest destinations for autumn';

  @override
  String get agentActionCreateTrip => 'Create trip';

  @override
  String agentActionSaveGeneratedTrip(Object destination) {
    return 'Create trip for $destination';
  }

  @override
  String agentActionCreateTripForDays(
    Object destination,
    int days,
    Object pace,
  ) {
    return 'Create a $days-day $pace itinerary for $destination';
  }

  @override
  String agentActionCreateTripForSeason(Object destination) {
    return 'Plan a trip to $destination for its best season';
  }

  @override
  String agentActionFillPacking(Object template, Object trip) {
    return 'Add the “$template” packing list to “$trip”';
  }

  @override
  String get agentActionGeneratePreparation => 'Create departure checklist';

  @override
  String get agentActionOpenTrip => 'Open trip details';

  @override
  String get agentActionApplyComfortablePace =>
      'Reassign activities at a relaxed pace';

  @override
  String get agentActionApplyCompactPace =>
      'Reassign activities at a packed pace';

  @override
  String get agentActionComfortablePace => 'Relaxed pace';

  @override
  String get agentActionCompactPace => 'Packed pace';

  @override
  String get agentSourceLocal => 'Local assistant';

  @override
  String agentSourceRemoteModel(Object model) {
    return 'Model: $model';
  }

  @override
  String get agentSourceRequestError => 'Model request error';

  @override
  String get agentSourceItineraryEngine => 'Local itinerary engine';

  @override
  String get agentSourcePackingEngine => 'Local packing engine';

  @override
  String get agentSourceDestinationCatalog => 'Destination catalog';

  @override
  String get agentSourceItineraryAnalysis => 'Local itinerary analysis';

  @override
  String get agentEmptyPromptReply =>
      'Tell me your destination or trip length and I can help plan it.';

  @override
  String agentPlanIntro(Object destination, int days, Object pace) {
    return 'Here is a $days-day itinerary for $destination ($pace):';
  }

  @override
  String agentPlanDay(int day, Object activities) {
    return 'Day $day: $activities';
  }

  @override
  String get agentPlanFreeActivity => 'Free time';

  @override
  String get agentPlanNearbyExplore => 'Explore nearby';

  @override
  String get agentPlanRelaxedWalk => 'Free time · explore at your own pace';

  @override
  String agentPlanFooter(Object destination, Object season) {
    return '$destination is a good fit for $season. Use the button below to save this itinerary to My Trips.';
  }

  @override
  String agentPackingIntro(Object template, Object target) {
    return 'Here is a “$template” packing list for $target:';
  }

  @override
  String get agentUpcomingTripTarget => 'your next trip';

  @override
  String get agentPackingAlternatives =>
      'You can also ask for an island, hiking, or winter packing list.';

  @override
  String get agentAskDestination =>
      'Which destination are you checking? Here are the available options:';

  @override
  String agentDestinationSeasonItem(Object destination, Object season) {
    return '$destination ($season)';
  }

  @override
  String agentDestinationTagItem(Object destination, Object tags) {
    return '$destination — $tags';
  }

  @override
  String agentSeasonReply(Object destination, Object season) {
    return 'The best time to visit $destination is $season.';
  }

  @override
  String get agentSeasonBookingTip =>
      'Book peak-season accommodation 1–2 months ahead.';

  @override
  String get agentSeasonSpring => 'spring';

  @override
  String get agentSeasonSummer => 'summer';

  @override
  String get agentSeasonAutumn => 'autumn';

  @override
  String get agentSeasonWinter => 'winter';

  @override
  String get agentRecommendationsRecent =>
      'These destinations look like good options right now:';

  @override
  String agentRecommendationsSeason(Object season) {
    return 'Destinations for a $season trip:';
  }

  @override
  String get agentRecommendationsFooter =>
      'Tell me which destination you would like to explore.';

  @override
  String get agentHelpTitle => 'I can help you with:';

  @override
  String agentHelpPlan(Object example) {
    return '· Plan a trip, for example, “$example”';
  }

  @override
  String agentHelpPacking(Object example) {
    return '· Prepare a packing list, for example, “$example”';
  }

  @override
  String agentHelpSeason(Object example) {
    return '· Find the best travel season, for example, “$example”';
  }

  @override
  String agentHelpDestinations(Object example) {
    return '· Get destination ideas, for example, “$example”';
  }

  @override
  String get agentHelpTripReview =>
      '· Check trip conflicts or adjust the itinerary pace';

  @override
  String agentHelpDestinationList(Object destinations) {
    return 'Destinations in the local catalog: $destinations.';
  }

  @override
  String agentTripInsightIntro(Object trip) {
    return 'I checked the local data for “$trip”:';
  }

  @override
  String get agentPackingTemplateGeneral => 'General';

  @override
  String get agentPackingTemplateIsland => 'Island';

  @override
  String get agentPackingTemplateCityWalk => 'City walk';

  @override
  String get agentPackingTemplateHiking => 'Hiking';

  @override
  String get agentPackingTemplateWinter => 'Winter';

  @override
  String get memoriesTitle => 'Trip memories';

  @override
  String get memoriesAddMediaTooltip => 'Add media reference';

  @override
  String get memoriesLocalStatsDescription =>
      'Stats use local trip data. Media references store only a URI or platform identifier';

  @override
  String get memoriesMediaReferences => 'Media references';

  @override
  String memoriesMediaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# items',
      one: '# item',
    );
    return '$_temp0';
  }

  @override
  String get memoriesEmptyTitle => 'No media memories yet';

  @override
  String get memoriesEmptyDescription =>
      'Paste a local image path or system media identifier. Backups do not copy image files';

  @override
  String memoriesDayMedia(int day) {
    return 'Media for day $day';
  }

  @override
  String memoriesMediaLocation(int day, Object uri) {
    return 'Day $day · $uri';
  }

  @override
  String get memoriesStatTrip => 'Trip';

  @override
  String get memoriesStatActivities => 'Activities';

  @override
  String get memoriesStatTodos => 'To-dos';

  @override
  String get memoriesStatPacking => 'Packing';

  @override
  String get memoriesStatBookings => 'Bookings';

  @override
  String get memoriesStatMemories => 'Memories';

  @override
  String memoriesDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return '$_temp0';
  }

  @override
  String memoriesCompletedOfTotal(Object completed, Object total) {
    return '$completed/$total';
  }

  @override
  String get memoriesAddMediaTitle => 'Add media reference';

  @override
  String get memoriesDayLabel => 'Trip day';

  @override
  String memoriesDayOption(int day) {
    return 'Day $day';
  }

  @override
  String get memoriesMediaUriLabel => 'Local URI or media identifier';

  @override
  String get memoriesMediaUriHint =>
      'For example, content://media/... or /storage/...';

  @override
  String get memoriesCaptionOptional => 'Caption (optional)';

  @override
  String get memoriesMediaUriRequired => 'Enter a media URI or identifier';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonNoActivities => 'Nothing planned';

  @override
  String get commonTripEnded => 'Ended';

  @override
  String get commonTripOngoing => 'In progress';

  @override
  String get commonTripLeavesToday => 'Departs today';

  @override
  String get commonTripLeavesTomorrow => 'Departs tomorrow';

  @override
  String commonTripLeavesInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Departs in # days',
      one: 'Departs in # day',
    );
    return '$_temp0';
  }

  @override
  String commonShareTripTitle(Object title) {
    return 'Trip: $title';
  }

  @override
  String commonShareDestination(Object destination) {
    return 'Destination: $destination';
  }

  @override
  String commonShareDates(Object dates) {
    return 'Dates: $dates';
  }

  @override
  String commonShareMembers(Object members) {
    return 'Travelers: $members';
  }

  @override
  String commonShareNote(Object note) {
    return 'Note: $note';
  }

  @override
  String get commonShareItinerary => 'Itinerary:';

  @override
  String tripShareShortSummary(
    Object title,
    Object destination,
    int days,
    Object dates,
    int activities,
    int journals,
    Object spent,
  ) {
    return 'Trip: $title · $destination · $days days\n$dates · $activities activities · $journals journal entries$spent';
  }

  @override
  String tripShareSpent(Object amount) {
    return ' · Spent $amount';
  }

  @override
  String get tripShareStatisticsHeading => 'Trip statistics:';

  @override
  String tripShareActivityProgress(int done, int total) {
    return 'Activities completed: $done/$total';
  }

  @override
  String tripShareTodoProgress(int done, int total) {
    return 'To-dos completed: $done/$total';
  }

  @override
  String tripSharePackingProgress(int done, int total) {
    return 'Packing prepared: $done/$total';
  }

  @override
  String tripShareBookingJournalMedia(int bookings, int journals, int media) {
    return 'Bookings: $bookings · Journal entries: $journals · Memories: $media';
  }

  @override
  String tripShareExpense(Object amount) {
    return 'Expenses: $amount';
  }

  @override
  String get tripShareNoActivities => 'No activities planned';

  @override
  String tripShareJournalEntry(Object title, Object text) {
    return 'Memory · $title: $text';
  }

  @override
  String tripShareMediaEntry(Object caption) {
    return 'Media · $caption';
  }

  @override
  String get tripShareQuickNote => 'Quick note';

  @override
  String commonShareDay(int day, Object date) {
    return 'Day $day · $date';
  }

  @override
  String get expenseNoRecords => 'No records yet';

  @override
  String get expenseCategoryTransport => 'Transport';

  @override
  String get expenseCategoryAccommodation => 'Accommodation';

  @override
  String get expenseCategoryFood => 'Food';

  @override
  String get expenseCategoryTicket => 'Tickets';

  @override
  String get expenseCategoryShopping => 'Shopping';

  @override
  String get expenseCategoryOther => 'Other';

  @override
  String get expenseSelfMember => 'Me';

  @override
  String expenseBudgetSpent(Object amount) {
    return 'Counted in budget: $amount';
  }

  @override
  String get expenseEditBudget => 'Edit budget';

  @override
  String get expenseBudgetUnset => 'CNY · No budget set';

  @override
  String expenseBudgetAmount(Object amount) {
    return 'CNY budget $amount';
  }

  @override
  String expenseBudgetRemaining(Object amount) {
    return 'Remaining $amount';
  }

  @override
  String expenseBudgetOverrun(Object amount) {
    return 'Over budget by $amount';
  }

  @override
  String get expenseSelfPaid => 'Paid by me';

  @override
  String get expenseOthersPaid => 'Paid by others';

  @override
  String get expensePersonalShare => 'My share';

  @override
  String expensePersonalShareAmount(Object currency, Object amount) {
    return 'My share $currency $amount';
  }

  @override
  String get expenseNotInPersonalShare => 'Not included in my share';

  @override
  String get expenseAddEntry => 'Add expense';

  @override
  String get expenseAddManualRate => 'Add manual exchange rate';

  @override
  String get expenseEmptyBudgetAndExpenses => 'No budget or expenses yet.';

  @override
  String get expenseEmptyExpenses => 'No expenses yet.';

  @override
  String expensePaymentContributors(Object summary) {
    return 'Paid by: $summary';
  }

  @override
  String get expenseEditDetails => 'Edit expense';

  @override
  String get expenseOutstandingTitle => 'Unsettled shares';

  @override
  String get expenseOutstandingEmpty => 'No unsettled shares';

  @override
  String get expenseSettlementSuggestionsTitle =>
      'Settlement suggestions (CNY only)';

  @override
  String get expenseManualRatesTitle => 'Manual exchange rates';

  @override
  String get expenseManualRateDisclaimer =>
      'For your reference only; not a live exchange rate.';

  @override
  String expenseRateUpdated(Object date) {
    return 'Updated $date';
  }

  @override
  String get expenseDeleteRate => 'Delete rate';

  @override
  String get expenseMyCategoryTitle => 'My spending by category';

  @override
  String get expenseMyCategoryEmpty => 'No personal spending yet';

  @override
  String get expenseAllCategoryTitle => 'All expenses by category';

  @override
  String get expenseFormInvalid => 'Enter an item and an amount greater than 0';

  @override
  String get expenseTitleLabel => 'Item';

  @override
  String get expenseTitleExample => 'For example: dinner';

  @override
  String get expenseAmountYuanLabel => 'Amount (CNY)';

  @override
  String get expensePayerLabel => 'Payer';

  @override
  String get expenseParticipantsLabel => 'People sharing this expense';

  @override
  String get expenseUnallocatedPayerHint =>
      'Without participants, the expense is attributed to its payer.';

  @override
  String get expenseBudgetInvalid => 'Enter a budget greater than 0';

  @override
  String get expenseBudgetAmountCnyLabel => 'Budget (CNY)';

  @override
  String get expenseClearBudget => 'Clear budget';

  @override
  String get expenseBaseCurrency => 'Base currency';

  @override
  String get expenseQuoteCurrency => 'Quote currency';

  @override
  String get expenseRateLabel => 'Rate';

  @override
  String get expenseRateInvalid =>
      'Enter different currencies and a rate greater than 0';

  @override
  String get expenseCancel => 'Cancel';

  @override
  String get expenseSave => 'Save';

  @override
  String get expenseDetailTitle => 'Expense details';

  @override
  String get expenseUnavailable => 'Expense unavailable';

  @override
  String get expenseAmountLabel => 'Amount';

  @override
  String get expenseCategoryLabel => 'Category';

  @override
  String get expensePaymentDetailsTitle => 'Payment details';

  @override
  String expensePaymentFullAmount(Object amount) {
    return 'Full amount: $amount';
  }

  @override
  String expensePaymentTotalProgress(Object paid, Object total) {
    return 'Paid $paid / total $total';
  }

  @override
  String get expenseAddPayer => 'Add payer';

  @override
  String get expenseRemovePayer => 'Remove payer';

  @override
  String get expensePaymentMemberLabel => 'Paid by';

  @override
  String get expensePaymentAmountLabel => 'Amount';

  @override
  String get expensePaymentTotalMismatch =>
      'Payment amounts must equal the expense total';

  @override
  String get expensePaymentInvalid =>
      'Enter a valid payment amount greater than 0';

  @override
  String get expensePaymentDuplicateMember => 'Each payer must be unique';

  @override
  String get expenseMultiPayerRequiresAllocation =>
      'Select at least one participant when there are multiple payers';

  @override
  String get expenseAllocationsTitle => 'People sharing this expense';

  @override
  String get expenseSettlementTitle => 'Shares and settlement';

  @override
  String get expenseAllocationChangedHint =>
      'Saving the amount or participants recalculates settlement status for changed shares.';

  @override
  String get expenseUnallocated => 'Not shared';

  @override
  String get expenseAllocationPreviewHint =>
      'Enter a valid amount to preview shares';

  @override
  String get expenseTransactionDetailsTitle => 'Transaction details';

  @override
  String get expenseTransactionTimeLabel => 'Transaction time';

  @override
  String get expenseTransactionTimeUnset => 'Not set';

  @override
  String get expenseClearTransactionTime => 'Clear transaction time';

  @override
  String get expenseChooseTransactionTime => 'Choose transaction time';

  @override
  String get expenseTransactionNumberLabel => 'Transaction number';

  @override
  String get expenseMerchantOrderNumberLabel => 'Merchant order number';

  @override
  String get expenseReceiptPhotoLabel => 'Receipt photo';

  @override
  String get expenseAddReceiptPhoto => 'Add photo';

  @override
  String get expenseReplaceReceiptPhoto => 'Replace receipt photo';

  @override
  String get expenseRemoveReceiptPhoto => 'Remove receipt photo';

  @override
  String get expenseSaveBeforeSettle =>
      'Save the amount or participants before updating settlement status';

  @override
  String get expenseSaveReceiptFirst =>
      'Save the receipt image before updating settlement status';

  @override
  String get expenseSaveValidation => 'Enter a valid item, amount, and payer';

  @override
  String get tripDetailMissingTitle => 'Trip not found';

  @override
  String get tripDetailMissingMessage => 'This trip may have been deleted.';

  @override
  String get tripDetailShareTrip => 'Share trip';

  @override
  String get tripDetailEditTrip => 'Edit trip';

  @override
  String get tripDetailDeleteTrip => 'Delete trip';

  @override
  String tripDetailDeleteConfirm(Object title) {
    return 'Move \"$title\" to Recycle Bin? You can restore it from Profile.';
  }

  @override
  String get tripDetailTabItinerary => 'Itinerary';

  @override
  String get tripDetailTabBookings => 'Bookings';

  @override
  String get tripDetailTabTodos => 'To-dos';

  @override
  String get tripDetailTabPacking => 'Packing';

  @override
  String get tripDetailTabBudget => 'Budget';

  @override
  String get tripDetailTabJournal => 'Journal';

  @override
  String get tripDetailTabPreparation => 'Preparation';

  @override
  String get tripDetailTabDocuments => 'Documents';

  @override
  String get tripDetailTabMemories => 'Memories';

  @override
  String get tripDetailShareShortTitle => 'Short summary';

  @override
  String get tripDetailShareShortSubtitle => 'For quick sharing in chat';

  @override
  String get tripDetailShareFullTitle => 'Full text';

  @override
  String get tripDetailShareFullSubtitle =>
      'Includes daily plans, statistics, and journal entries';

  @override
  String get tripDetailShareBundleTitle => 'Safe sharing bundle';

  @override
  String get tripDetailShareBundleSubtitle =>
      'JSON format; documents and emergency contacts are excluded by default';

  @override
  String get tripDetailShareOpened => 'System share sheet opened';

  @override
  String get tripDetailContentCopied => 'Content copied';

  @override
  String get tripDetailNoTimeConflicts => 'No schedule conflicts found';

  @override
  String get tripDetailNoTimeConflictsDetail =>
      'Adjacent activities on the same day were checked using HH:mm times.';

  @override
  String tripDetailTimeConflictCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# time conflicts',
      one: '# time conflict',
    );
    return '$_temp0';
  }

  @override
  String tripDetailTimeOverlap(Object first, Object second) {
    return '\"$first\" overlaps with \"$second\"';
  }

  @override
  String get tripDetailBudgetExceeded => 'Budget exceeded';

  @override
  String tripDetailBudgetExceededDetail(Object spent, Object budget) {
    return 'Recorded CNY spending is $spent against a budget of $budget. Other currencies are not converted.';
  }

  @override
  String get tripDetailBudgetNearLimit => 'Budget nearly reached';

  @override
  String tripDetailBudgetNearLimitDetail(int percent) {
    return '$percent% of the CNY budget has been used. Leave some room for local transport and the return trip.';
  }

  @override
  String tripDetailUnpackedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# packing items are not confirmed',
      one: '# packing item is not confirmed',
    );
    return '$_temp0';
  }

  @override
  String get tripDetailUnpackedItemsDetail =>
      'Check items off before departure to reduce the chance of forgetting documents or essentials.';

  @override
  String tripDetailUnfinishedPreparation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# preparation tasks remain',
      one: '# preparation task remains',
    );
    return '$_temp0';
  }

  @override
  String get tripDetailUnfinishedPreparationDetail =>
      'Prioritize documents, visas, insurance, and payments with the nearest deadlines.';

  @override
  String tripDetailBusyDay(int day) {
    return 'Day $day is busy';
  }

  @override
  String tripDetailBusyDayDetail(int count) {
    return 'There are $count activities that day. Consider spreading some across days with open time.';
  }

  @override
  String get tripDetailFlexibleItinerary => 'The itinerary has room to breathe';

  @override
  String get tripDetailFlexibleItineraryDetail =>
      'With no more than two activities a day, there is room for exploring and resting.';

  @override
  String get tripDetailInsightUnavailable => 'Insight unavailable';

  @override
  String get tripDetailInsightUnavailableDetail =>
      'This trip insight could not be generated right now.';

  @override
  String get tripDetailAddPreparation => 'Add preparation task';

  @override
  String get tripDetailPreparationChecklist => 'Departure checklist';

  @override
  String tripDetailPreparationProgress(int done, int total) {
    return '$done of $total completed';
  }

  @override
  String get tripDetailPreparationIntro =>
      'Keep documents, visas, insurance, and departure checks together here.';

  @override
  String get tripDetailGenerateDefaultChecklist => 'Generate a basic checklist';

  @override
  String get tripDetailTaskName => 'Task name';

  @override
  String get tripDetailTaskNameHint =>
      'For example, check your passport expiration date';

  @override
  String get tripDetailTaskType => 'Task type';

  @override
  String get tripDetailDueDate => 'Due date';

  @override
  String get tripDetailOptionalNote => 'Note (optional)';

  @override
  String get tripDetailTaskNameRequired => 'Enter a task name';

  @override
  String tripDetailMilestoneDue(Object kind, Object date) {
    return '$kind · Due $date';
  }

  @override
  String get tripDetailMilestoneDocument => 'Documents';

  @override
  String get tripDetailMilestoneVisa => 'Visa';

  @override
  String get tripDetailMilestoneInsurance => 'Insurance';

  @override
  String get tripDetailMilestonePayment => 'Payment';

  @override
  String get tripDetailMilestoneDeparture => 'Departure';

  @override
  String get tripDetailMilestoneCustom => 'Custom';

  @override
  String get tripDetailOverdue => 'Overdue';

  @override
  String get tripDetailDocumentsAndInsurance => 'Documents and insurance';

  @override
  String get tripDetailAddDocument => 'Add document';

  @override
  String get tripDetailSensitiveInfoPrivacy =>
      'Sensitive information stays on this device and is not included in text shares.';

  @override
  String get tripDetailNoSensitiveInfo => 'No sensitive information yet';

  @override
  String get tripDetailSensitiveInfoHint =>
      'Store passport, visa, and insurance policy numbers and expiration dates here.';

  @override
  String tripDetailDocumentExpires(Object date) {
    return 'Expires $date';
  }

  @override
  String get tripDetailHideSensitiveInfo => 'Hide information';

  @override
  String get tripDetailShowSensitiveInfo => 'Show information';

  @override
  String get tripDetailEmergencyContacts => 'Emergency contacts';

  @override
  String get tripDetailAddContact => 'Add contact';

  @override
  String get tripDetailNoEmergencyContacts => 'No emergency contacts yet';

  @override
  String get tripDetailEmergencyContactsHint =>
      'Add a family member, tour leader, or insurance assistance number.';

  @override
  String get tripDetailAddSensitiveInfo => 'Add sensitive information';

  @override
  String get tripDetailDocumentType => 'Type';

  @override
  String get tripDetailPassport => 'Passport';

  @override
  String get tripDetailDocumentName => 'Name';

  @override
  String get tripDetailDocumentNameHint => 'For example, my passport';

  @override
  String get tripDetailDocumentNumber => 'Number or policy number';

  @override
  String get tripDetailOptionalExpiry => 'Expiration date (optional)';

  @override
  String get tripDetailNotSet => 'Not set';

  @override
  String get tripDetailDocumentRequired => 'Enter a name and number';

  @override
  String get tripDetailAddEmergencyContact => 'Add emergency contact';

  @override
  String get tripDetailContactName => 'Name';

  @override
  String get tripDetailContactRelationship => 'Relationship';

  @override
  String get tripDetailContactRelationshipHint =>
      'For example, family member or tour leader';

  @override
  String get tripDetailContactPhone => 'Phone';

  @override
  String get tripDetailContactRequired => 'Enter a name and phone number';

  @override
  String get tripDetailContactDefault => 'Contact';

  @override
  String get tripDetailPreview => 'Preview';

  @override
  String get tripDetailEdit => 'Edit';

  @override
  String get tripDetailEmptyItinerary =>
      'Nothing is planned yet. Select \"Add\" on a day to start.';

  @override
  String get tripDetailSmartChecks => 'Smart checks';

  @override
  String get tripDetailLocalDataOnly => 'Based on local data only';

  @override
  String get tripDetailGeneratePreparationList =>
      'Generate preparation checklist';

  @override
  String get tripDetailAdjustPace => 'Adjust to a relaxed pace';

  @override
  String tripDetailDayHeader(int day, Object date) {
    return 'Day $day · $date';
  }

  @override
  String get tripDetailEditDayRoute => 'Edit this day\'s route';

  @override
  String get tripDetailSwapDayRoute => 'Swap this day\'s route';

  @override
  String tripDetailSwapRouteWithDay(int day) {
    return 'Swap route with Day $day';
  }

  @override
  String tripDetailDepartureTime(Object time) {
    return 'Departs at $time';
  }

  @override
  String tripDetailArrivalTime(Object time) {
    return 'Arrives at $time';
  }

  @override
  String get tripDetailMoveToAnotherDay => 'Move to another day';

  @override
  String tripDetailMoveActivityToDay(int day) {
    return 'Move to Day $day';
  }

  @override
  String tripDetailTicketPrice(Object price) {
    return 'Ticket price: $price';
  }

  @override
  String tripDetailTicketValidity(Object start, Object end) {
    return 'Valid $start to $end';
  }

  @override
  String get tripDetailUnlimited => 'No limit';

  @override
  String tripDetailAddActivityTitle(int day) {
    return 'Day $day · Add activity';
  }

  @override
  String get tripDetailActivityContent => 'Activity';

  @override
  String get tripDetailActivityContentHint =>
      'For example, Kiyomizu-dera, lunch, or the airport bus';

  @override
  String get tripDetailActivityTimeHint => 'Morning / 14:00';

  @override
  String get tripDetailActivityNoteHint =>
      'Reservation number, opening time, or something to eat';

  @override
  String get tripDetailActivityRequired => 'Enter an activity';

  @override
  String get tripDetailBookingFlight => 'Flight';

  @override
  String get tripDetailBookingHotel => 'Hotel';

  @override
  String get tripDetailBookingTrain => 'Train';

  @override
  String get tripDetailBookingOther => 'Other';

  @override
  String get tripDetailAddBooking => 'Add booking';

  @override
  String get tripDetailBookingEmpty =>
      'Keep flight, hotel, and train confirmation details here for easy reference.';

  @override
  String tripDetailBookingConfirmationNo(Object confirmationNo) {
    return 'Confirmation $confirmationNo';
  }

  @override
  String tripDetailBookingDateRange(Object start, Object end) {
    return '$start to $end';
  }

  @override
  String tripDetailBookingStartDate(Object date) {
    return 'Date $date';
  }

  @override
  String get tripDetailBookingTitle => 'Title';

  @override
  String get tripDetailBookingTitleHint =>
      'For example, MU5137 Shanghai Pudong–Osaka';

  @override
  String get tripDetailBookingProviderOptional =>
      'Airline or platform (optional)';

  @override
  String get tripDetailBookingProviderHint =>
      'For example, China Eastern or Trip.com';

  @override
  String get tripDetailBookingConfirmationOptional =>
      'Confirmation number (optional)';

  @override
  String get tripDetailBookingConfirmationHint => 'PNR / order number';

  @override
  String get tripDetailSelectDate => 'Choose date';

  @override
  String get tripDetailEndDateOptional => 'End date (optional)';

  @override
  String get tripDetailNoteOptional => 'Note (optional)';

  @override
  String get tripDetailBookingNoteHint => 'Check-in counter or check-in time';

  @override
  String get tripDetailBookingTitleRequired => 'Enter a title';

  @override
  String get tripDetailAddTodo => 'Add to-do';

  @override
  String get tripDetailTodoHint => 'For example, book a hotel';

  @override
  String get tripDetailTodoEmpty =>
      'No to-dos yet. Keep flight, hotel, and visa tasks here before departure.';

  @override
  String get tripDetailChoosePackingTemplate => 'Choose a packing template';

  @override
  String get tripDetailPackingTemplateGeneral => 'General';

  @override
  String get tripDetailPackingTemplateIsland => 'Island';

  @override
  String get tripDetailPackingTemplateCityWalk => 'City walk';

  @override
  String get tripDetailPackingTemplateHiking => 'Hiking';

  @override
  String get tripDetailPackingTemplateWinter => 'Winter';

  @override
  String get tripDetailGeneratePackingTemplate => 'Use a template';

  @override
  String get tripDetailAddPackingItem => 'Add item';

  @override
  String get tripDetailPackingItemHint => 'For example, swimsuit';

  @override
  String tripDetailPackingProgress(int done, int total) {
    return '$done of $total packed';
  }

  @override
  String get tripDetailPackingEmpty =>
      'The packing list is empty. Use a template or add items manually.';

  @override
  String get tripDetailPackingDeleteTitle => 'Delete packing item';

  @override
  String tripDetailPackingDeleteConfirm(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get tripDetailWriteJournal => 'Write an entry';

  @override
  String get tripDetailJournalEmpty =>
      'Jot down moments as you travel and turn them into a journal of memories.';

  @override
  String get tripDetailJournalTitleOptional => 'Title (optional)';

  @override
  String get tripDetailJournalTitleHint => 'For example, matcha in Arashiyama';

  @override
  String get tripDetailJournalBody => 'Entry';

  @override
  String get tripDetailJournalBodyHint =>
      'What happened today that is worth remembering?';

  @override
  String get tripDetailJournalBodyRequired => 'Write something before saving.';

  @override
  String get tripDetailMoodOkay => '😐 Okay';

  @override
  String get tripDetailMoodFine => '🙂 Fine';

  @override
  String get tripDetailMoodHappy => '😄 Happy';

  @override
  String get tripDetailMoodSurprised => '🤩 Surprised';

  @override
  String get tripDetailMoodUnforgettable => '🥹 Unforgettable';

  @override
  String get routeReservationRequired => 'Advance reservation required';

  @override
  String get routeReservationAdvanceDays => 'Days in advance';

  @override
  String get routeReservationAdvanceDaysInvalid =>
      'Enter a whole number from 1 to 365';

  @override
  String get tripReservationsTabTitle => 'Ticket reservations';

  @override
  String get tripReservationsEmptyTitle => 'No reservations needed';

  @override
  String get tripReservationsEmptyMessage =>
      'Attractions marked as requiring advance reservations will appear here.';

  @override
  String tripReservationsDay(int day, Object date) {
    return 'Day $day · $date';
  }

  @override
  String tripReservationsVisitDate(Object date) {
    return 'Visit date: $date';
  }

  @override
  String tripReservationsDeadline(Object date) {
    return 'Reserve by: $date';
  }

  @override
  String tripReservationsAdvanceNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Reserve # days in advance',
      one: 'Reserve 1 day in advance',
      zero: 'Reserve on the visit date',
    );
    return '$_temp0';
  }

  @override
  String get tripReservationsAddToCalendar => 'Add calendar reminder';

  @override
  String tripReservationsCalendarEventTitle(Object place) {
    return 'Reservation: $place';
  }

  @override
  String tripReservationsCalendarEventDescription(
    Object place,
    Object visitDate,
    int days,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Reservation reminder for $place: reserve # days before your visit on $visitDate.',
      one:
          'Reservation reminder for $place: reserve 1 day before your visit on $visitDate.',
      zero: 'Reservation reminder for $place: reserve on the visit date.',
    );
    return '$_temp0';
  }

  @override
  String get tripReservationsCalendarSaved =>
      'Reminder added to the system calendar';

  @override
  String get tripReservationsCalendarCancelled => 'Calendar reminder cancelled';

  @override
  String get tripReservationsCalendarUnsupported =>
      'The system calendar is not supported on this device';

  @override
  String get tripReservationsCalendarPermissionDenied =>
      'The calendar could not be opened. Check calendar permissions and try again.';

  @override
  String get tripReservationsCalendarInvalid =>
      'Reservation details are invalid, so a reminder cannot be created';

  @override
  String get tripReservationsCalendarError =>
      'Could not add the calendar reminder. Try again.';

  @override
  String get discoverShowMap => 'Map view';

  @override
  String get discoverShowCatalog => 'Destination catalog';

  @override
  String get mapDestinationLabel => 'Destination';

  @override
  String get mapFeaturedAttractions => 'Featured attractions';

  @override
  String get mapNearbyAttractions => 'Attractions nearby';

  @override
  String get mapLocateNearby => 'Locate me and refresh nearby attractions';

  @override
  String get mapLocationPermissionDenied =>
      'Location permission was denied. Allow access and try again.';

  @override
  String get mapLocationUnavailable =>
      'Could not get your location. Try again later.';

  @override
  String get mapSearchHint => 'Search places or addresses';

  @override
  String get mapSearchButton => 'Search';

  @override
  String get mapSearchPromptTitle => 'Search Petal map places';

  @override
  String get mapSearchPromptMessage =>
      'Search for stations, attractions, or addresses using Petal MapKit.';

  @override
  String get mapSearching => 'Searching places';

  @override
  String get mapSearchResults => 'Search results';

  @override
  String get mapSearchEmptyTitle => 'No places found';

  @override
  String get mapSearchEmptyMessage => 'Try another search term.';

  @override
  String get recycleBin => 'Recycle Bin';

  @override
  String get recycleEmpty => 'Recycle Bin is empty';

  @override
  String get recycleRestore => 'Restore trip';

  @override
  String get recycleRestored => 'Trip restored';

  @override
  String get recycleRestoreFailed =>
      'Could not restore the trip. It may already exist.';

  @override
  String get recycleDeletePermanently => 'Delete permanently';

  @override
  String recycleDeleteConfirm(Object title) {
    return 'Permanently delete \"$title\"? This cannot be undone.';
  }

  @override
  String get recycleDeleted => 'Trip permanently deleted';

  @override
  String get recycleDeleteFailed => 'Could not delete the trip. Try again.';

  @override
  String get mapPickPlaceTitle => 'Choose a place from the map';

  @override
  String get tripActivityMapTitle => 'Location';

  @override
  String get tripActivityMapMissingCoordinates =>
      'No map location has been selected for this place.';

  @override
  String get tripActivityMapChooseLocation => 'Choose map location';

  @override
  String get tripActivityMapRetry => 'Retry map';

  @override
  String get mapErrorAuthFailed => 'Petal MapKit authorization failed';

  @override
  String get mapErrorNotEnabled => 'Petal MapKit is not enabled for this app';

  @override
  String get mapErrorNetworkUnavailable =>
      'Network unavailable. The map service could not be reached.';

  @override
  String get mapErrorNoResult => 'The map service returned no results';

  @override
  String get mapErrorRouteFailed => 'Petal could not plan this route';

  @override
  String get mapErrorUnsupportedMode =>
      'This route mode is not supported on this device';

  @override
  String get mapErrorInvalidData => 'The map service returned invalid data';

  @override
  String get mapErrorUnavailable => 'The map service is currently unavailable';

  @override
  String get tripDetailPreviewDayRoute =>
      'Preview this day\'s route on the map';

  @override
  String routePreviewTitle(int day) {
    return 'Day $day route';
  }

  @override
  String get routePreviewDriving => 'Driving';

  @override
  String get routePreviewWalking => 'Walking';

  @override
  String get routePreviewCycling => 'Cycling';

  @override
  String get routePreviewPlanning => 'Planning route';

  @override
  String get routePreviewMissingCoordinatesTitle =>
      'Add place coordinates to see the full route';

  @override
  String routePreviewMissingCoordinates(Object places) {
    return 'Not located: $places';
  }

  @override
  String get routePreviewEditLocations => 'Edit places';

  @override
  String get routePreviewNoPlaces =>
      'There are no mapped places in this day\'s itinerary';

  @override
  String get routePreviewNeedsTwoPlaces =>
      'At least two located places are required to plan a route';

  @override
  String get routePreviewPlaceOrder => 'Route order for this day';

  @override
  String get routePreviewExpandOrder => 'Expand route order';

  @override
  String get routePreviewCollapseOrder => 'Collapse route order';

  @override
  String get routePreviewNotLocated => 'Not located';

  @override
  String get routePreviewRouteUnavailable =>
      'The road route is currently unavailable';

  @override
  String get routePreviewSelectPlace => 'Select a map place';

  @override
  String get routePreviewOnlyOnePlace =>
      'Only one place is located for this day, so a road route cannot be planned';

  @override
  String get transferStorageUnavailable =>
      'The app\'s local file directory is unavailable on this platform';

  @override
  String get transferPhotoUnavailable =>
      'A backup photo could not be read or restored';

  @override
  String get transferArchiveCreateFailed =>
      'The ZIP backup could not be created';

  @override
  String get transferExportCancelled => 'Backup export was cancelled or failed';

  @override
  String get transferWriteFailed => 'The backup file could not be written';

  @override
  String get transferExportFailed => 'The ZIP backup could not be exported';

  @override
  String get transferArchiveNotSelected => 'No ZIP backup file was selected';

  @override
  String get transferArchiveSizeInvalid =>
      'The ZIP file is empty or exceeds the size limit';

  @override
  String get transferArchiveDuplicateFiles =>
      'The ZIP contains duplicate files';

  @override
  String get transferArchiveJsonMissing =>
      'The ZIP does not contain a valid trip data file';

  @override
  String get transferArchivePhotoInvalid =>
      'The ZIP contains invalid photo data';

  @override
  String get transferArchiveInvalid => 'The ZIP file is invalid or corrupted';

  @override
  String get transferReadFailed =>
      'The backup could not be read or its photos restored';

  @override
  String get transferImportFailed => 'The ZIP backup could not be imported';

  @override
  String get transferJsonInvalid => 'The backup is not valid JSON';

  @override
  String get transferJsonMissingData =>
      'The backup is missing trip or favorite data';

  @override
  String get transferBackupInvalid =>
      'The backup data is invalid or unreadable';

  @override
  String get transferShareMissingTrip =>
      'The trip share bundle is missing required trip information';

  @override
  String get transferShareTripInvalid =>
      'The shared trip has an invalid destination or date range';

  @override
  String get transferShareDuplicateTrip =>
      'A trip with this ID already exists, so it was not imported';

  @override
  String get transferShareInvalid =>
      'The trip share bundle is invalid or corrupted';

  @override
  String get transferShareUnreadable =>
      'The trip share bundle could not be read';

  @override
  String get passportTitle => 'Travel passport';

  @override
  String get passportCoverBlue => 'Blue';

  @override
  String get passportCoverForest => 'Forest';

  @override
  String get passportCoverSunset => 'Sunset';

  @override
  String passportLevel(int level) {
    return 'Lv. $level';
  }

  @override
  String passportXp(int xp) {
    return '$xp XP';
  }

  @override
  String passportNextLevel(int xp) {
    return '$xp XP to your next level';
  }

  @override
  String get passportStartHint =>
      'Grow through useful preparation and real memories';

  @override
  String get passportPreparation => 'Ready for departure';

  @override
  String get passportDailyRecord => 'Today’s travel record';

  @override
  String get passportReflection => 'Travel reflection';

  @override
  String get passportWeeklyKit => 'This week’s travel kit';

  @override
  String get passportLocalHint =>
      'No sign-in needed. Your passport and kits stay on this device and are included in full backups.';

  @override
  String get passportStamps => 'Earned stamps';

  @override
  String get passportNoStamps =>
      'Complete an accepted challenge to earn your first stamp.';

  @override
  String get passportChallenges => 'Challenges';

  @override
  String get passportKits => 'Kits';

  @override
  String get passportCovers => 'Covers';

  @override
  String get passportHistory => 'History';

  @override
  String get passportVoluntaryHint =>
      'Accept at your own pace. Inactivity, cancellation and missed deadlines never remove earned XP or limit existing features.';

  @override
  String get passportNoChallenges =>
      'This period’s challenges are complete. You can still organize kits; new invitations arrive next period.';

  @override
  String passportPreparationRequirement(int count) {
    return 'After accepting, complete these $count unfinished preparation items. Targets are fixed: deleting items does not complete them, and adding items does not increase rewards.';
  }

  @override
  String get passportDailyRequirement =>
      'After accepting, add a meaningful journal entry for today’s trip day, or a valid expense recorded today. Once per trip per day; spending more never increases the reward.';

  @override
  String get passportReflectionRequirement =>
      'After accepting, save this finished trip’s todo or packing items as a kit with a useful lesson. Once per trip. A copied trip must first earn its own preparation or daily record reward.';

  @override
  String get passportWeeklyRequirement =>
      'After accepting, create a useful kit or meaningfully edit an existing one. No trip needed, once per week; saving identical content does not count.';

  @override
  String passportReward(int base, int bonus) {
    return 'Base $base XP · On-time bonus $bonus XP';
  }

  @override
  String passportBaseReward(int xp) {
    return 'Earn $xp XP on completion';
  }

  @override
  String passportDeadline(String date) {
    return 'Deadline: $date';
  }

  @override
  String get passportPreparationConsequence =>
      'After the deadline, only the prospective bonus is lost; late completion still earns base XP. Editing trip dates does not extend this deadline.';

  @override
  String get passportPreparationLate =>
      'Past the deadline: completion still earns base XP; the on-time bonus is no longer available.';

  @override
  String get passportReflectionConsequence =>
      'Reflection has no deadline. Record your lesson when you are ready; earned XP stays safe.';

  @override
  String get passportPeriodConsequence =>
      'Unfinished rewards expire at the end of this period. You can accept a new challenge next period; earned XP stays safe.';

  @override
  String passportTargetProgress(int done, int total) {
    return 'Fixed targets: $done / $total completed';
  }

  @override
  String get passportSourceMissing =>
      'The source trip was removed. Restore it to continue; earned honors are kept.';

  @override
  String get passportAccept => 'Accept challenge';

  @override
  String get passportResume => 'Resume challenge';

  @override
  String get passportCancelChallenge => 'Cancel challenge';

  @override
  String get passportAcceptUnavailable =>
      'This challenge changed or its period ended. Review its current state and try again.';

  @override
  String get passportSaveReflection => 'Save a reflection kit';

  @override
  String get passportCreateKit => 'Create kit';

  @override
  String get passportEditKit => 'Edit kit';

  @override
  String get passportKitsHint =>
      'Keep useful preparation and lessons for your next trip. Existing trip and packing templates remain freely available.';

  @override
  String get passportNoKits =>
      'No personal kits yet. Make one even when you have no trip planned.';

  @override
  String passportKitCounts(int todos, int packing) {
    return '$todos todos · $packing packing items';
  }

  @override
  String get passportApplyKit => 'Apply to a trip';

  @override
  String get passportDeleteKit => 'Delete kit';

  @override
  String passportDeleteKitConfirm(String name) {
    return 'Delete “$name”? Earned XP, stamps and items already added to trips are kept.';
  }

  @override
  String get passportKitNeedsTrip =>
      'Create another trip that has not ended before applying this kit.';

  @override
  String get passportApplyKitHint =>
      'Choose a trip to add fresh, unfinished todo and packing items. Expenses, journals and completion states are not copied.';

  @override
  String get passportKitApplied => 'Added fresh, unfinished items';

  @override
  String get passportKitApplyUnavailable =>
      'The kit or trip changed and cannot be applied. Please choose again.';

  @override
  String get passportKitEditorHint =>
      'Enter reusable todo and packing items, one per line, with at least one item. Saving does not automatically accept a challenge.';

  @override
  String get passportReflectionEditorHint =>
      'These items come from your trip. Add a useful lesson for next time.';

  @override
  String get passportKitName => 'Kit name';

  @override
  String get passportKitNameRequired => 'Enter a kit name';

  @override
  String get passportKitTodos => 'Todo items';

  @override
  String get passportKitPacking => 'Packing items';

  @override
  String get passportKitOnePerLine => 'One item per line';

  @override
  String get passportKitLesson => 'Lesson for next time';

  @override
  String get passportKitLessonRequired => 'Write a lesson for next time';

  @override
  String get passportKitNeedsItems => 'Add at least one todo or packing item';

  @override
  String get passportKitSaveFailed =>
      'Could not save. Check the kit contents and whether the source trip still exists.';

  @override
  String get passportKitSaved => 'Kit saved';

  @override
  String get passportCoversHint =>
      'Preview every cover below. Switch freely once unlocked; XP is never spent.';

  @override
  String get passportCoverUnlocked => 'Unlocked';

  @override
  String passportCoverLocked(int xp) {
    return 'Unlock at $xp total XP';
  }

  @override
  String get passportUseCover => 'Use cover';

  @override
  String get passportCoverUsed => 'In use';

  @override
  String get passportCoverUnavailable =>
      'This cover is not unlocked yet. Check your current XP.';

  @override
  String get passportCopySummary => 'Copy passport summary';

  @override
  String passportShareSummary(
    int level,
    int xp,
    int stamps,
    int kits,
    String cover,
  ) {
    return 'My Tripwise travel passport\nLv. $level · $xp XP\n$stamps stamps · $kits personal kits\nCover: $cover\nReal preparation and travel lessons for the next journey.';
  }

  @override
  String get passportSummaryCopied =>
      'Passport summary copied. Paste it to share.';

  @override
  String get passportHistoryHint =>
      'Only challenges you actually accepted appear here. Past trips do not generate invented history.';

  @override
  String get passportNoHistory =>
      'No challenges accepted yet. Your history starts here.';

  @override
  String get passportStatusActive => 'In progress';

  @override
  String get passportStatusCancelled => 'Cancelled';

  @override
  String get passportStatusCompleted => 'Completed';

  @override
  String get passportStatusExpired => 'Period ended';

  @override
  String passportHistoryStatus(String status, int xp) {
    return '$status · Earned $xp XP';
  }

  @override
  String get passportArchivedTrip => 'Removed trip';
}

/// The translations for English, as used in the United States (`en_US`).
class AppLocalizationsEnUs extends AppLocalizationsEn {
  AppLocalizationsEnUs() : super('en_US');
}
