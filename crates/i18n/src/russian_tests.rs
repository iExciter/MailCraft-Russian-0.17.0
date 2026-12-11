// SPDX-FileCopyrightText: MailCraft contributors
// SPDX-License-Identifier: MIT OR Apache-2.0
//! Russian interface language: availability, locale selection, plural forms and conventions.

use crate::Lang;
use crate::plural::Rule;

#[test]
fn russian_is_offered_and_selected_for_russian_locales() {
    assert!(Lang::available().contains(&Lang::Russian));
    assert_eq!(Lang::Russian.picker_name(), "Русский (предварительная версия)");
    assert_eq!(Lang::from_code("ru-RU"), Some(Lang::Russian));
    assert_eq!(Lang::from_code("ru_RU.UTF-8"), Some(Lang::Russian));
    assert_eq!(Lang::from_pref("auto", Some("ru-RU")), Lang::Russian);
    assert_eq!(Lang::from_pref("ru", None), Lang::Russian);
    assert_eq!(Lang::Russian.t("Inbox"), "Входящие");
    assert_eq!(Lang::Russian.folder("Sent Items"), "Отправленные");
}

#[test]
fn russian_has_three_plural_forms() {
    let r = Rule::from_header(
        "nplurals=3; plural=(n%10==1 && n%100!=11 ? 0 : n%10>=2 && n%10<=4 && (n%100<12 || n%100>14) ? 1 : 2);",
    );
    assert_eq!(r, Rule::Russian);
    let forms: Vec<usize> = [1, 2, 4, 5, 11, 12, 14, 21, 22, 25, 101, 111, 112, 114, 121]
        .iter()
        .map(|n| r.index(*n))
        .collect();
    assert_eq!(forms, [0, 1, 1, 2, 2, 2, 2, 0, 1, 2, 0, 2, 2, 2, 0]);
    assert_eq!(r.forms(), 3);
    assert_eq!(Lang::Russian.tn(2, "{n} message", "{n} messages"), "{n} сообщения");
}

#[test]
fn russian_uses_day_first_dates_and_a_monday_week() {
    let c = Lang::Russian.conventions();
    assert_eq!((c.twelve_hour, c.week_start, c.pad_numeric, c.day_first), (false, 0, true, true));
}
