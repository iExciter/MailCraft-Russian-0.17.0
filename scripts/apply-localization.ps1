param(
    [Parameter(Mandatory = $true)][string]$UpstreamRoot,
    [Parameter(Mandatory = $true)][string]$OverlayRoot
)
$ErrorActionPreference = 'Stop'

function Replace-Once([string]$RelativePath, [string]$Old, [string]$New) {
    $path = Join-Path $UpstreamRoot $RelativePath
    $content = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
    $first = $content.IndexOf($Old, [System.StringComparison]::Ordinal)
    if ($first -lt 0) { throw "Expected source text not found in $RelativePath" }
    if ($content.IndexOf($Old, $first + $Old.Length, [System.StringComparison]::Ordinal) -ge 0) {
        throw "Source text is ambiguous in $RelativePath"
    }
    $content = $content.Substring(0, $first) + $New + $content.Substring($first + $Old.Length)
    [System.IO.File]::WriteAllText($path, $content, [System.Text.UTF8Encoding]::new($false))
}

$manifest = [System.IO.File]::ReadAllText((Join-Path $UpstreamRoot 'Cargo.toml'))
if ($manifest -notmatch 'version\s*=\s*"0\.17\.1"') { throw 'Upstream source is not MailCraft 0.17.1' }

Replace-Once 'crates/i18n/src/lib.rs' @'
#[cfg(test)]
mod polish_tests;
#[cfg(test)]
mod portuguese_tests;
'@ @'
#[cfg(test)]
mod polish_tests;
#[cfg(test)]
mod russian_tests;
#[cfg(test)]
mod portuguese_tests;
'@

Replace-Once 'crates/i18n/src/lib.rs' @'
    Dutch,
    Romanian,
    Hungarian,
'@ @'
    Dutch,
    Romanian,
    Russian,
    Hungarian,
'@

Replace-Once 'crates/i18n/src/lib.rs' @'
    pub const ALL: [Lang; 19] = [
'@ @'
    pub const ALL: [Lang; 20] = [
'@

Replace-Once 'crates/i18n/src/lib.rs' @'
        Lang::Dutch,
        Lang::Romanian,
        Lang::Hungarian,
'@ @'
        Lang::Dutch,
        Lang::Romanian,
        Lang::Russian,
        Lang::Hungarian,
'@

# Make the Windows Installer package Russian and use WiX's Russian standard dialogs.
Replace-Once 'packaging/windows/mailcraft.wxs' 'Language="1033"' 'Language="1049"'
Replace-Once 'packaging/windows/mailcraft.wxs' 'Value="Launch MailCraft"' 'Value="Запустить MailCraft"'
Replace-Once 'packaging/windows/package.ps1' '-ext WixToolset.UI.wixext -ext WixToolset.Util.wixext `' '-ext WixToolset.UI.wixext -ext WixToolset.Util.wixext -culture ru-RU `'
Replace-Once 'packaging/windows/package.ps1' "MailCraft is dual-licensed under the MIT License or the Apache License, Version 2.0, at your option. Both license texts follow. Bundled fonts and other third-party material keep their own open licenses, listed in NOTICE and ATTRIBUTION.md at https://github.com/UCSLabs/mailcraft. The US English spelling dictionary keeps its own copyright notice, installed beside the program as LICENSE-en_US-dictionary.txt." "MailCraft распространяется на условиях лицензии MIT или Apache License 2.0 по выбору пользователя. Ниже приведены тексты обеих лицензий. Шрифты и другие сторонние материалы распространяются на собственных условиях; сведения о них приведены в файлах NOTICE и ATTRIBUTION.md на https://github.com/UCSLabs/mailcraft. Словарь проверки правописания для американского английского сопровождается отдельным уведомлением об авторских правах, которое устанавливается рядом с программой."

Replace-Once 'crates/i18n/src/lib.rs' @'
            Lang::Dutch => "nl",
            Lang::Romanian => "ro",
            Lang::Hungarian => "hu",
'@ @'
            Lang::Dutch => "nl",
            Lang::Romanian => "ro",
            Lang::Russian => "ru",
            Lang::Hungarian => "hu",
'@

Replace-Once 'crates/i18n/src/lib.rs' @'
            "nl" => Some(Lang::Dutch),
            "ro" => Some(Lang::Romanian),
            "hu" => Some(Lang::Hungarian),
'@ @'
            "nl" => Some(Lang::Dutch),
            "ro" => Some(Lang::Romanian),
            "ru" => Some(Lang::Russian),
            "hu" => Some(Lang::Hungarian),
'@

Replace-Once 'crates/i18n/src/lib.rs' @'
            Lang::Dutch => "Nederlands",
            Lang::Romanian => "Română",
            Lang::Hungarian => "Magyar",
'@ @'
            Lang::Dutch => "Nederlands",
            Lang::Romanian => "Română",
            Lang::Russian => "Русский",
            Lang::Hungarian => "Magyar",
'@

Replace-Once 'crates/i18n/src/lib.rs' @'
                | Lang::Dutch
                | Lang::Romanian
                | Lang::Hungarian
'@ @'
                | Lang::Dutch
                | Lang::Romanian
                | Lang::Russian
                | Lang::Hungarian
'@

Replace-Once 'crates/i18n/src/lib.rs' @'
            "Nederlands (voorbeeld)",
            "Română (previzualizare)",
            "Magyar (előzetes)",
'@ @'
            "Nederlands (voorbeeld)",
            "Română (previzualizare)",
            "Русский (предварительная версия)",
            "Magyar (előzetes)",
'@

Replace-Once 'crates/i18n/src/plural.rs' @'
    /// Three forms (`plural=(n==1 ? 0 : n%10>=2 && n%10<=4 && (n%100<10 || n%100>=20) ? 1 : 2)`): Polish.
    /// One for 1; another for counts ending 2 to 4 except 12 to 14 (2, 22, 104); the third for the rest.
    Polish,
'@ @'
    /// Three forms (`plural=(n==1 ? 0 : n%10>=2 && n%10<=4 && (n%100<10 || n%100>=20) ? 1 : 2)`): Polish.
    /// One for 1; another for counts ending 2 to 4 except 12 to 14 (2, 22, 104); the third for the rest.
    /// Three forms for Russian: 1; 2–4 except 12–14; all other counts.
    Russian,
    Polish,
'@

Replace-Once 'crates/i18n/src/plural.rs' @'
            Rule::Polish => match n {
'@ @'
            Rule::Russian => match n {
                n if n % 10 == 1 && n % 100 != 11 => 0,
                n if (2..=4).contains(&(n % 10)) && !(12..=14).contains(&(n % 100)) => 1,
                _ => 2,
            },
            Rule::Polish => match n {
'@

Replace-Once 'crates/i18n/src/plural.rs' @'
            Rule::Romanian | Rule::Polish | Rule::Czech => 3,
'@ @'
            Rule::Romanian | Rule::Russian | Rule::Polish | Rule::Czech => 3,
'@

Replace-Once 'crates/i18n/src/plural.rs' @'
            (Some(3), Some("n==1?0:(n==0||(n%100>0&&n%100<20))?1:2")) => Rule::Romanian,
            (Some(3), Some("n==1?0:n%10>=2&&n%10<=4&&(n%100<10||n%100>=20)?1:2")) => Rule::Polish,
'@ @'
            (Some(3), Some("n==1?0:(n==0||(n%100>0&&n%100<20))?1:2")) => Rule::Romanian,
            (Some(3), Some("n%10==1&&n%100!=11?0:n%10>=2&&n%10<=4&&(n%100<12||n%100>14)?1:2")) => Rule::Russian,
            (Some(3), Some("n==1?0:n%10>=2&&n%10<=4&&(n%100<10||n%100>=20)?1:2")) => Rule::Polish,
'@

Replace-Once 'crates/i18n/src/date.rs' @'
            Lang::Polish | Lang::Slovenian | Lang::Czech => Conventions { twelve_hour: false, week_start: 0, pad_numeric: true, day_first: true },
'@ @'
            Lang::Polish | Lang::Slovenian | Lang::Czech | Lang::Russian => Conventions { twelve_hour: false, week_start: 0, pad_numeric: true, day_first: true },
'@

Replace-Once 'crates/ui-egui/src/dates.rs' @'
        Lang::Romanian => &Lang::Romanian,
        Lang::Hungarian => &Lang::Hungarian,
'@ @'
        Lang::Romanian => &Lang::Romanian,
        Lang::Russian => &Lang::Russian,
        Lang::Hungarian => &Lang::Hungarian,
'@

# The settings picker intentionally offers only Russian and English. Keep the
# full upstream language registry intact for catalogue compilation and tests.
Replace-Once 'crates/ui-egui/src/backstage.rs' @'
        let auto = app.ui.language == crate::i18n::AUTO;
        let cur = app.language();
        let shown = if auto { tl!("Automatic").to_string() } else { name(cur) };
        egui::ComboBox::from_id_salt("opt_language").selected_text(shown).show_ui(ui, |ui| {
            if ui.selectable_label(auto, tl!("Automatic")).clicked() {
                let _ = app.run("ui.language", json!({"language": crate::i18n::AUTO}));
            }
            for l in crate::i18n::Lang::available() {
                if ui.selectable_label(!auto && l == cur, name(l)).clicked() {
                    let _ = app.run("ui.language", json!({"language": l.code()}));
                }
            }
        });
'@ @'
        let cur = app.language();
        egui::ComboBox::from_id_salt("opt_language").selected_text(name(cur)).show_ui(ui, |ui| {
            for l in [crate::i18n::Lang::Russian, crate::i18n::Lang::English] {
                if ui.selectable_label(l == cur, name(l)).clicked() {
                    let _ = app.run("ui.language", json!({"language": l.code()}));
                }
            }
        });
'@

# Credit the independent Russian localization team on About > About.
Replace-Once 'crates/ui-egui/src/dialogs.rs' @'
                    ui.label(egui::RichText::new(tl!("Made by UCS Labs")).color(t.text_dim));
                });
'@ @'
                    ui.label(egui::RichText::new(tl!("Made by UCS Labs")).color(t.text_dim));
                });
                ui.label(tl!("Russian localization: Konstantin Yankovoy (iExciter) and ChatGPT."));
'@

Replace-Once 'crates/ui-egui/src/lib.rs' @'
    /// Interface language: `auto` or a language code.
    pub language: String,
'@ @'
    /// Interface language: auto or a language code.
    pub language: String,
    /// One-time migration of the upstream Automatic default to Russian in this localized build.
    #[serde(default)]
    pub russian_default_migrated: bool,
'@

Replace-Once 'crates/ui-egui/src/lib.rs' @'
            language: i18n::AUTO.into(),
            options: fresh_options(),
'@ @'
            language: "ru".into(),
            russian_default_migrated: true,
            options: fresh_options(),
'@

Replace-Once 'crates/ui-egui/src/lib.rs' @'
        r#"{"language": "auto"|"en"|"fr"|"de"|"es"|"it"|"nl"|"ro"|"hu"|"pl"|"sl"|"cs"|"zh_CN"|"ka"|"ja"|"he"|"pt_BR"|"pt_PT"|"tr"|"pseudo"}"#,
'@ @'
        r#"{"language": "auto"|"en"|"fr"|"de"|"es"|"it"|"nl"|"ro"|"ru"|"hu"|"pl"|"sl"|"cs"|"zh_CN"|"ka"|"ja"|"he"|"pt_BR"|"pt_PT"|"tr"|"pseudo"}"#,
'@

Replace-Once 'apps/mailcraft/src/main.rs' @'
        Ok(ui) => return (Some(ui), None),
'@ @'
        Ok(mut ui) => {
            if !ui.russian_default_migrated {
                // A previously installed upstream copy used Automatic by default. Change only
                // that implicit choice; preserve an explicitly selected language.
                if ui.language.eq_ignore_ascii_case("auto") {
                    ui.language = "ru".into();
                }
                ui.russian_default_migrated = true;
            }
            return (Some(ui), None);
        }
'@

$catalogueSource = Join-Path $OverlayRoot 'crates\i18n\po\ru.po'
$catalogueTarget = Join-Path $UpstreamRoot 'crates\i18n\po\ru.po'
New-Item -ItemType Directory -Force -Path (Split-Path $catalogueTarget) | Out-Null
Copy-Item -LiteralPath $catalogueSource -Destination $catalogueTarget -Force
Copy-Item -LiteralPath (Join-Path $OverlayRoot 'crates\i18n\src\russian_tests.rs') -Destination (Join-Path $UpstreamRoot 'crates\i18n\src\russian_tests.rs') -Force


# Recolour the original MailCraft artwork in a Vice City-inspired neon palette.
# The vector geometry remains the upstream artwork; xtask regenerates every platform icon from it.
$iconPath = Join-Path $UpstreamRoot 'assets/app-icon/source/mailcraft.svg'
$icon = [System.IO.File]::ReadAllText($iconPath, [System.Text.Encoding]::UTF8)
$palette = [ordered]@{
    '#4fd8ff' = '#ff83d2'
    '#0f68f0' = '#8c42ff'
    '#0634c4' = '#17145f'
    '#3fa9f6' = '#23d8ff'
    '#b4d4fb' = '#f7c4f0'
    '#6d9ff1' = '#6b47c9'
    '#9acffc' = '#ff8bd1'
    '#4d97f2' = '#b63cff'
    '#6f9cf1' = '#f45bb8'
    '#1c69e2' = '#ff3fa4'
    '#58d3fb' = '#35e7ff'
    '#3f96f3' = '#00a9e8'
    '#9ee6ff' = '#d9fbff'
    '#c9f0ff' = '#eafcff'
    '#03237e' = '#160a55'
}
foreach ($old in $palette.Keys) {
    if (-not $icon.Contains($old)) { throw "Expected original icon colour $old was not found" }
    $icon = $icon.Replace($old, $palette[$old])
}
[System.IO.File]::WriteAllText($iconPath, $icon, [System.Text.UTF8Encoding]::new($false))

Write-Output 'Russian localization overlay applied to the pinned MailCraft 0.17.1 source.'
