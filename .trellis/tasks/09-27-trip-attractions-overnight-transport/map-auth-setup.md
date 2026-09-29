# HarmonyOS MapKit Setup And Verified State

## Required Setup

This project uses native `@kit.MapKit` and bundle `com.azurekiln.tripwise`.
Its minimum SDK is HarmonyOS 5.1(API 18). The official preparation guide states
that HarmonyOS 5.0.2(API 14) and later require no manually configured Client ID
or public-key fingerprint. Android/web API-key setup is not this integration.

1. AGC > Development and Services > the project > the HarmonyOS application >
   Open Capabilities Management > enable Map Service.
2. After enabling it, request a new debug Profile for the intended application,
   development certificate and registered device. A Profile generated before
   enabling the capability does not gain it when the console switch changes.
3. Configure the matching Profile, certificate and keystore in DevEco Signing
   Configs, then rebuild and install the signed HAP. DevEco 6 Beta5+ can enable
   Map Kit through Signing Configs > Enable open capabilities > Map Kit > Apply.

## Evidence On 2026-09-28

- Flutter map authorization feedback maps native `1002600003` to
  `MAP_AUTH_FAILED`. The provider defines this as app authentication failure;
  `1002600004` separately identifies missing map permission.
- The current local debug Profile contains `com.huawei.service.mapkit` and
  matches this app bundle. Its development certificate matches the configured
  PEM chain's leaf certificate. The first two certificates are CA certificates,
  so selecting only the first PEM block gives a misleading mismatch result.
- The previous `build/ohos/hap/entry-default-signed.hap` dated September 27
  embedded an older Profile without MapKit permission and an older certificate.
  `hap-sign-tool verify-app` and CMS decoding confirmed the missing capability.
- The device's app was updated on September 28 with a certificate and app
  identifier matching the current signing material. The installed Profile's
  actual capability payload was not extracted. Therefore the old build artifact
  alone does not prove the device still uses that old Profile.
- Before the authorized installation, the bounded device log cache contained
  no matching authentication or missing-map-permission error lines.
- The rebuilt debug HAP passes `verify-app` and embeds the current Profile,
  certificate and `com.huawei.service.mapkit` capability. Device verification
  followed after explicit user approval, as recorded below.

## Native Display Follow-Up

POI results alone do not establish that MapComponent initialized or rendered.
The adapter had a confirmed missing-argument defect: an omitted center reached
`Map.get` as `undefined`. It also required a null initialization error rather
than accepting the SDK's undefined success value. These defects are corrected,
along with early Dart status delivery and stale asynchronous update handling.

The new HAP from this follow-up passes compilation and signature verification.
Its debug Profile matches `com.azurekiln.tripwise` and contains the MapKit
capability as a property of `app-services-capabilities`. Full Flutter tests and
native adapter regressions pass. After explicit user approval, the new HAP was
installed as an update and launched. Screenshots confirm visible tiles and
markers in the place picker, plus visible tiles, markers and route polylines in
daily route preview at different camera scales. These screens no longer show
the unavailable error. Native initialization logged `nativeCode=0`. Current
signing configuration supports this observed map display; no further AGC change
was required for the smoke check. Other provider operations and pages have not
been exhaustively tested on the device.

For a device run of this package, filter hilog by tag `TripwiseMap`. The output
contains only stage, view ID and numeric native code. Initialization and
rendering failures remain distinguishable; a render-stage failure can concern
markers or polylines even if the controller initialized. No matching failure
was obtained from the earlier bounded device log cache. Do not infer a network
permission or AGC configuration problem without its actual native error.

## Official References

- [MapKit preparation](https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/map-config-agc.md)
- [MapKit error codes](https://developer.huawei.com/consumer/cn/doc/doccenter-references/api/errorcode-map.md)
