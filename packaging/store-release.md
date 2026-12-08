# Store release targets

## Devices

- Apple App Store: iPad only. The iOS export preset must use device family `2` (iPad). Do not enable iPhone support.
- Google Play: large-screen Android tablets only. Keep `normal` and `small` screen support disabled; enable `large` and `xlarge`.
- Do not list or target phones in either store.

## Price

- Intended Swedish storefront price: 49 SEK on each store.
- Set the price in App Store Connect and Google Play Console when the store listings are created. Store prices are account-side metadata and are not set by the game export preset.

## Release checks

- Export and launch on a supported iPad and a large-screen Android tablet.
- Confirm each store listing excludes phones.
- Confirm the Swedish storefront displays 49 SEK before submitting for review.
- Complete the platform signing and store listing setup in the respective developer consoles.
