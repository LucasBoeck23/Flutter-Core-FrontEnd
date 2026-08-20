function show($file, $lines) {
  $content = Get-Content "lib\src\$file"
  foreach ($l in $lines) {
    Write-Host "${file}:${l} : $($content[$l-1])"
  }
}
show 'app/state.dart' @(138)
show 'components/core_app_shell.dart' @(12)
show 'configurator/core_configurator.dart' @(18)
show 'layout/core_layout_preset.dart' @(55)
show 'layout/role_layout_presets.dart' @(100,101)
show 'storage/core_shared_preferences_storage_adapter.dart' @(36)
show 'storage/core_storage_adapter.dart' @(6)
show 'configurator/sections.dart' @(183,386)
