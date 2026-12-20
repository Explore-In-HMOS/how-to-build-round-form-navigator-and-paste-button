# How To Build Round Form Navigator And Paste Button

HarmonyOS smart watch codelab for a step-by-step task form on a round screen: four steps (Set Goal, Calculate Route, Set Reminder, Complete Task), each with a title, a ring `Progress` showing the step position, a description and three sub-tasks. Back and Next/Complete buttons move between steps, the last step shows a completion toast, and a security `PasteButton` reads text from the system pasteboard without a permission prompt and shows it in a "From clipboard" card. The page scrolls with an `ArcScrollBar` along the round edge. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model, single page (`pages/Index`, struct `RoundTaskNavigator`) |
| SDK | HarmonyOS 6.0.1(21), target and compatible (`build-profile.json5`) |
| Kits | Basic Services Kit (`pasteboard`), ArkUI (`PasteButton`, `ArcScrollBar`, `promptAction`, `Progress`) |
| Permissions | None (`PasteButton` grants one-time pasteboard access on tap) |
| Bundle | `com.hmosdemos.wearable.how_to_build_round_form_navigator_and_paste_button` |
| Tested on | Huawei Watch 5 |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | Steps data, navigation (`nextStep`, `prevStep`, `completeAllTasks`), paste handler, sub-task builder, UI |
| `entry/src/main/ets/models/TaskData.ets` | `TaskData` interface and `getPriorityColor`; not used |
| `entry/src/main/resources/base/profile/route_map.json` | Names `TaskListPageBuilder` and `TaskDetailPageBuilder`, which do not exist; `module.json5` does not reference it, so it has no effect |

## How the form works

- Only `currentStepIndex` and `clipboardContent` are `@State`; `taskSteps` is a plain field, so changing `isCompleted` re-renders only when the index changes too (the badge does not appear after Complete on the last step).
- `handlePasteClick` reads the pasteboard only when the result is `PasteButtonOnClickResult.SUCCESS`; keep pasteboard reads inside that callback, since access is granted per tap.
- `navPathStack` is declared but not used; there is no `Navigation`.

## Build and run

1. Open the repository root in DevEco Studio 6.0 or later (SDK 6.0.1(21)); the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature, or a manual profile with the watch UDID.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch or the emulator; copy some text first to test the paste button. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Do not resize or restyle `PasteButton` beyond what the security component allows; invalid styling makes the tap fail with an error result.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
