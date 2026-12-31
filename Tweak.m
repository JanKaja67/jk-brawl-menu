#import <mach/mach_time.h>
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <dlfcn.h>
#import <math.h>

#pragma mark - Helpers

static UIColor *jkHex(uint32_t hex, CGFloat alpha) {
    return [UIColor colorWithRed:((hex >> 16) & 0xFF)/255.0
                           green:((hex >> 8) & 0xFF)/255.0
                            blue:(hex & 0xFF)/255.0
                           alpha:alpha];
}

static CGFloat jkClamp(CGFloat v, CGFloat lo, CGFloat hi) {
    return v < lo ? lo : (v > hi ? hi : v);
}

#pragma mark - Localization

static NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *gLangs;
static NSString *gLangCode = @"en";

static void jkInitLangs(void) {
    gLangs = @{
        @"en": @{
            @"app_name": @"JK MENU", @"tagline": @"v1.0 • iOS", @"search": @"Search features",
            @"tab_main": @"Main", @"tab_combat": @"Combat", @"tab_visual": @"Visual",
            @"tab_utility": @"Utility", @"tab_settings": @"Settings",
            @"features": @"FEATURES", @"on": @"On", @"off": @"Off", @"close": @"Close",
            @"select_mod": @"Select a module", @"select_mod_desc": @"Tap a module to edit its settings.",
            @"mod_autododge": @"Auto Dodge", @"mod_autododge_desc": @"Dodge enemy shots automatically",
            @"mod_smartaim": @"Smart Aim", @"mod_smartaim_desc": @"Redirect shots to nearest enemy",
            @"mod_crosshair": @"Crosshair", @"mod_crosshair_desc": @"Custom center crosshair overlay",
            @"mod_esp": @"Enemy ESP", @"mod_esp_desc": @"Draw boxes around enemies",
            @"mod_trail": @"Dodge Indicator", @"mod_trail_desc": @"Flash when dodging",
            @"mod_strafe": @"Strafe Assist", @"mod_strafe_desc": @"Auto strafe movement",
            @"mod_tap": @"Tap Assist", @"mod_tap_desc": @"Faster tap response",
            @"mod_joy": @"Joystick Boost", @"mod_joy_desc": @"Increase stick responsiveness",
            @"set_dodge_chance": @"Dodge Chance", @"set_dodge_react": @"Reaction Time",
            @"set_dodge_dist": @"Dodge Distance", @"set_dodge_strength": @"Dodge Strength",
            @"set_dodge_cd": @"Dodge Cooldown", @"set_dodge_team": @"Ignore Teammates",
            @"set_aim_chance": @"Aim Chance", @"set_aim_react": @"Aim Reaction",
            @"set_aim_strength": @"Aim Strength", @"set_aim_smooth": @"Smoothness",
            @"set_aim_lead": @"Prediction Lead", @"set_aim_fov": @"Aim FOV",
            @"set_aim_fire": @"Auto Fire", @"set_cross_size": @"Crosshair Size",
            @"set_cross_opacity": @"Crosshair Opacity", @"set_esp_opacity": @"ESP Opacity",
            @"set_esp_dist": @"Show Distance", @"set_trail_opacity": @"Indicator Opacity",
            @"set_strafe_speed": @"Strafe Speed", @"set_tap_delay": @"Tap Delay",
            @"set_joy_mult": @"Joystick Multiplier", @"set_language": @"Language",
            @"set_theme": @"Theme", @"set_gui_scale": @"GUI Scale",
            @"set_gui_opacity": @"GUI Opacity", @"set_reset": @"Reset All Settings",
            @"theme_purple": @"Purple Red", @"theme_midnight": @"Midnight",
            @"theme_crimson": @"Crimson", @"theme_toxic": @"Toxic", @"theme_mono": @"Mono",
            @"lang_en": @"English", @"lang_de": @"Deutsch", @"lang_ru": @"Русский",
            @"lang_es": @"Español", @"lang_fr": @"Français",
            @"unit_pct": @"%", @"unit_ms": @" ms", @"settings_for": @"SETTINGS",
            @"reset_confirm": @"Reset all settings?", @"yes": @"Yes", @"no": @"No",
            @"dodge_chance_desc": @"Probability of dodging an incoming shot",
            @"dodge_react_desc": @"Delay before dodge starts",
            @"dodge_dist_desc": @"How far the dodge swipe goes",
            @"dodge_strength_desc": @"Swipe speed and force",
            @"dodge_cd_desc": @"Minimum time between dodges",
            @"dodge_team_desc": @"Never dodge teammates' shots",
            @"aim_chance_desc": @"Probability of aim correction",
            @"aim_react_desc": @"Delay before aim correction",
            @"aim_strength_desc": @"How strongly shots pull to target",
            @"aim_smooth_desc": @"Lower = smoother, higher = snappier",
            @"aim_lead_desc": @"Predict movement of enemy",
            @"aim_fov_desc": @"Detection radius around screen center",
            @"aim_fire_desc": @"Automatically release shot at target"
        },
        @"de": @{
            @"app_name": @"JK MENU", @"tagline": @"v1.0 • iOS", @"search": @"Features suchen",
            @"tab_main": @"Main", @"tab_combat": @"Kampf", @"tab_visual": @"Visuell",
            @"tab_utility": @"Utility", @"tab_settings": @"Einstellungen",
            @"features": @"FEATURES", @"on": @"An", @"off": @"Aus", @"close": @"Schließen",
            @"select_mod": @"Modul auswählen", @"select_mod_desc": @"Tippe ein Modul an, um Settings zu bearbeiten.",
            @"mod_autododge": @"Auto Dodge", @"mod_autododge_desc": @"Weicht Gegner-Schüssen automatisch aus",
            @"mod_smartaim": @"Smart Aim", @"mod_smartaim_desc": @"Lenkt Schüsse zum nächsten Gegner",
            @"mod_crosshair": @"Fadenkreuz", @"mod_crosshair_desc": @"Eigenes Fadenkreuz in der Mitte",
            @"mod_esp": @"Gegner ESP", @"mod_esp_desc": @"Zeichnet Boxen um Gegner",
            @"mod_trail": @"Dodge Indikator", @"mod_trail_desc": @"Blinkt beim Ausweichen",
            @"mod_strafe": @"Strafe Assist", @"mod_strafe_desc": @"Automatisches Strafen",
            @"mod_tap": @"Tap Assist", @"mod_tap_desc": @"Schnellere Tap-Reaktion",
            @"mod_joy": @"Joystick Boost", @"mod_joy_desc": @"Erhöht Joystick-Reaktion",
            @"set_dodge_chance": @"Ausweichchance", @"set_dodge_react": @"Reaktionszeit",
            @"set_dodge_dist": @"Ausweichdistanz", @"set_dodge_strength": @"Ausweichstärke",
            @"set_dodge_cd": @"Ausweich-Cooldown", @"set_dodge_team": @"Teammates ignorieren",
            @"set_aim_chance": @"Aim-Chance", @"set_aim_react": @"Aim-Reaktion",
            @"set_aim_strength": @"Aim-Stärke", @"set_aim_smooth": @"Geschmeidigkeit",
            @"set_aim_lead": @"Vorhaltung", @"set_aim_fov": @"Aim-FOV",
            @"set_aim_fire": @"Auto Fire", @"set_cross_size": @"Fadenkreuz-Größe",
            @"set_cross_opacity": @"Fadenkreuz-Deckkraft", @"set_esp_opacity": @"ESP-Deckkraft",
            @"set_esp_dist": @"Distanz anzeigen", @"set_trail_opacity": @"Indikator-Deckkraft",
            @"set_strafe_speed": @"Strafe-Geschwindigkeit", @"set_tap_delay": @"Tap-Verzögerung",
            @"set_joy_mult": @"Joystick-Multiplikator", @"set_language": @"Sprache",
            @"set_theme": @"Theme", @"set_gui_scale": @"GUI-Größe",
            @"set_gui_opacity": @"GUI-Deckkraft", @"set_reset": @"Alles zurücksetzen",
            @"theme_purple": @"Lila Rot", @"theme_midnight": @"Midnight",
            @"theme_crimson": @"Crimson", @"theme_toxic": @"Toxic", @"theme_mono": @"Mono",
            @"lang_en": @"English", @"lang_de": @"Deutsch", @"lang_ru": @"Русский",
            @"lang_es": @"Español", @"lang_fr": @"Français",
            @"unit_pct": @"%", @"unit_ms": @" ms", @"settings_for": @"SETTINGS",
            @"reset_confirm": @"Alle Einstellungen zurücksetzen?", @"yes": @"Ja", @"no": @"Nein",
            @"dodge_chance_desc": @"Wahrscheinlichkeit auszuweichen",
            @"dodge_react_desc": @"Verzögerung bevor Ausweichen startet",
            @"dodge_dist_desc": @"Wie weit der Ausweich-Swipe geht",
            @"dodge_strength_desc": @"Swipe-Geschwindigkeit und Kraft",
            @"dodge_cd_desc": @"Minimale Zeit zwischen Ausweichen",
            @"dodge_team_desc": @"Niemals Teamkameraden ausweichen",
            @"aim_chance_desc": @"Wahrscheinlichkeit der Zielkorrektur",
            @"aim_react_desc": @"Verzögerung vor Zielkorrektur",
            @"aim_strength_desc": @"Wie stark Schüsse zum Ziel gezogen werden",
            @"aim_smooth_desc": @"Niedrig = weich, hoch = direkt",
            @"aim_lead_desc": @"Bewegung des Gegners vorhersagen",
            @"aim_fov_desc": @"Erkennungsradius um Bildschirmmitte",
            @"aim_fire_desc": @"Schuss automatisch auf Ziel loslassen"
        },
        @"ru": @{
            @"app_name": @"JK MENU", @"tagline": @"v1.0 • iOS", @"search": @"Поиск функций",
            @"tab_main": @"Главная", @"tab_combat": @"Бой", @"tab_visual": @"Визуал",
            @"tab_utility": @"Утилиты", @"tab_settings": @"Настройки",
            @"features": @"ФУНКЦИИ", @"on": @"Вкл", @"off": @"Выкл", @"close": @"Закрыть",
            @"select_mod": @"Выберите модуль", @"select_mod_desc": @"Нажмите на модуль для настроек.",
            @"mod_autododge": @"Auto Dodge", @"mod_autododge_desc": @"Авто уклонение от выстрелов",
            @"mod_smartaim": @"Smart Aim", @"mod_smartaim_desc": @"Наводит выстрелы на врага",
            @"mod_crosshair": @"Прицел", @"mod_crosshair_desc": @"Свой прицел в центре",
            @"mod_esp": @"ESP врагов", @"mod_esp_desc": @"Рамки вокруг врагов",
            @"mod_trail": @"Индикатор уклонения", @"mod_trail_desc": @"Вспышка при уклонении",
            @"mod_strafe": @"Strafe Assist", @"mod_strafe_desc": @"Авто стрейф",
            @"mod_tap": @"Tap Assist", @"mod_tap_desc": @"Быстрый отклик тапа",
            @"mod_joy": @"Joystick Boost", @"mod_joy_desc": @"Усиление джойстика",
            @"set_dodge_chance": @"Шанс уклонения", @"set_dodge_react": @"Время реакции",
            @"set_dodge_dist": @"Дистанция уклонения", @"set_dodge_strength": @"Сила уклонения",
            @"set_dodge_cd": @"Кулдаун", @"set_dodge_team": @"Игнор союзников",
            @"set_aim_chance": @"Шанс наведения", @"set_aim_react": @"Реакция наведения",
            @"set_aim_strength": @"Сила наведения", @"set_aim_smooth": @"Плавность",
            @"set_aim_lead": @"Упреждение", @"set_aim_fov": @"FOV наведения",
            @"set_aim_fire": @"Авто выстрел", @"set_cross_size": @"Размер прицела",
            @"set_cross_opacity": @"Прозрачность прицела", @"set_esp_opacity": @"Прозрачность ESP",
            @"set_esp_dist": @"Показывать дистанцию", @"set_trail_opacity": @"Прозрачность индикатора",
            @"set_strafe_speed": @"Скорость стрейфа", @"set_tap_delay": @"Задержка тапа",
            @"set_joy_mult": @"Множитель джойстика", @"set_language": @"Язык",
            @"set_theme": @"Тема", @"set_gui_scale": @"Масштаб GUI",
            @"set_gui_opacity": @"Прозрачность GUI", @"set_reset": @"Сбросить всё",
            @"theme_purple": @"Фиолетовый", @"theme_midnight": @"Midnight",
            @"theme_crimson": @"Crimson", @"theme_toxic": @"Toxic", @"theme_mono": @"Mono",
            @"lang_en": @"English", @"lang_de": @"Deutsch", @"lang_ru": @"Русский",
            @"lang_es": @"Español", @"lang_fr": @"Français",
            @"unit_pct": @"%", @"unit_ms": @" мс", @"settings_for": @"НАСТРОЙКИ",
            @"reset_confirm": @"Сбросить настройки?", @"yes": @"Да", @"no": @"Нет",
            @"dodge_chance_desc": @"Вероятность уклонения от выстрела",
            @"dodge_react_desc": @"Задержка перед уклонением",
            @"dodge_dist_desc": @"Длина свайпа уклонения",
            @"dodge_strength_desc": @"Скорость и сила свайпа",
            @"dodge_cd_desc": @"Минимальное время между уклонениями",
            @"dodge_team_desc": @"Не уклоняться от союзников",
            @"aim_chance_desc": @"Вероятность коррекции прицела",
            @"aim_react_desc": @"Задержка перед коррекцией",
            @"aim_strength_desc": @"Сила притяжения выстрела к цели",
            @"aim_smooth_desc": @"Ниже = плавнее, выше = резче",
            @"aim_lead_desc": @"Предсказание движения врага",
            @"aim_fov_desc": @"Радиус обнаружения у центра",
            @"aim_fire_desc": @"Автоматически отпускать выстрел"
        },
        @"es": @{
            @"app_name": @"JK MENU", @"tagline": @"v1.0 • iOS", @"search": @"Buscar funciones",
            @"tab_main": @"Main", @"tab_combat": @"Combate", @"tab_visual": @"Visual",
            @"tab_utility": @"Utility", @"tab_settings": @"Ajustes",
            @"features": @"FUNCIONES", @"on": @"On", @"off": @"Off", @"close": @"Cerrar",
            @"select_mod": @"Selecciona un módulo", @"select_mod_desc": @"Toca un módulo para editar sus ajustes.",
            @"mod_autododge": @"Auto Dodge", @"mod_autododge_desc": @"Esquiva disparos enemigos automáticamente",
            @"mod_smartaim": @"Smart Aim", @"mod_smartaim_desc": @"Redirige disparos al enemigo más cercano",
            @"mod_crosshair": @"Mira", @"mod_crosshair_desc": @"Mira personalizada en el centro",
            @"mod_esp": @"ESP Enemigos", @"mod_esp_desc": @"Dibuja cajas alrededor de enemigos",
            @"mod_trail": @"Indicador Dodge", @"mod_trail_desc": @"Destello al esquivar",
            @"mod_strafe": @"Strafe Assist", @"mod_strafe_desc": @"Strafe automático",
            @"mod_tap": @"Tap Assist", @"mod_tap_desc": @"Respuesta de toque más rápida",
            @"mod_joy": @"Joystick Boost", @"mod_joy_desc": @"Aumenta respuesta del joystick",
            @"set_dodge_chance": @"Probabilidad Dodge", @"set_dodge_react": @"Tiempo de reacción",
            @"set_dodge_dist": @"Distancia Dodge", @"set_dodge_strength": @"Fuerza Dodge",
            @"set_dodge_cd": @"Cooldown Dodge", @"set_dodge_team": @"Ignorar aliados",
            @"set_aim_chance": @"Probabilidad Aim", @"set_aim_react": @"Reacción Aim",
            @"set_aim_strength": @"Fuerza Aim", @"set_aim_smooth": @"Suavidad",
            @"set_aim_lead": @"Predicción", @"set_aim_fov": @"FOV Aim",
            @"set_aim_fire": @"Auto disparo", @"set_cross_size": @"Tamaño mira",
            @"set_cross_opacity": @"Opacidad mira", @"set_esp_opacity": @"Opacidad ESP",
            @"set_esp_dist": @"Mostrar distancia", @"set_trail_opacity": @"Opacidad indicador",
            @"set_strafe_speed": @"Velocidad strafe", @"set_tap_delay": @"Retraso tap",
            @"set_joy_mult": @"Multiplicador joystick", @"set_language": @"Idioma",
            @"set_theme": @"Tema", @"set_gui_scale": @"Escala GUI",
            @"set_gui_opacity": @"Opacidad GUI", @"set_reset": @"Restablecer todo",
            @"theme_purple": @"Púrpura Rojo", @"theme_midnight": @"Midnight",
            @"theme_crimson": @"Crimson", @"theme_toxic": @"Toxic", @"theme_mono": @"Mono",
            @"lang_en": @"English", @"lang_de": @"Deutsch", @"lang_ru": @"Русский",
            @"lang_es": @"Español", @"lang_fr": @"Français",
            @"unit_pct": @"%", @"unit_ms": @" ms", @"settings_for": @"AJUSTES",
            @"reset_confirm": @"¿Restablecer todo?", @"yes": @"Sí", @"no": @"No",
            @"dodge_chance_desc": @"Probabilidad de esquivar",
            @"dodge_react_desc": @"Retraso antes de esquivar",
            @"dodge_dist_desc": @"Longitud del swipe",
            @"dodge_strength_desc": @"Velocidad y fuerza del swipe",
            @"dodge_cd_desc": @"Tiempo mínimo entre esquivas",
            @"dodge_team_desc": @"Nunca esquivar disparos de aliados",
            @"aim_chance_desc": @"Probabilidad de corrección",
            @"aim_react_desc": @"Retraso antes de corregir",
            @"aim_strength_desc": @"Fuerza de atracción al objetivo",
            @"aim_smooth_desc": @"Bajo = suave, alto = directo",
            @"aim_lead_desc": @"Predecir movimiento enemigo",
            @"aim_fov_desc": @"Radio de detección al centro",
            @"aim_fire_desc": @"Soltar disparo automáticamente"
        },
        @"fr": @{
            @"app_name": @"JK MENU", @"tagline": @"v1.0 • iOS", @"search": @"Rechercher",
            @"tab_main": @"Main", @"tab_combat": @"Combat", @"tab_visual": @"Visuel",
            @"tab_utility": @"Utilitaire", @"tab_settings": @"Paramètres",
            @"features": @"FONCTIONS", @"on": @"On", @"off": @"Off", @"close": @"Fermer",
            @"select_mod": @"Choisir un module", @"select_mod_desc": @"Touchez un module pour ses réglages.",
            @"mod_autododge": @"Auto Dodge", @"mod_autododge_desc": @"Esquive auto des tirs ennemis",
            @"mod_smartaim": @"Smart Aim", @"mod_smartaim_desc": @"Redirige les tirs vers l'ennemi",
            @"mod_crosshair": @"Réticule", @"mod_crosshair_desc": @"Réticule personnalisé au centre",
            @"mod_esp": @"ESP Ennemis", @"mod_esp_desc": @"Boîtes autour des ennemis",
            @"mod_trail": @"Indicateur Dodge", @"mod_trail_desc": @"Flash lors de l'esquive",
            @"mod_strafe": @"Strafe Assist", @"mod_strafe_desc": @"Strafe automatique",
            @"mod_tap": @"Tap Assist", @"mod_tap_desc": @"Réponse tactile plus rapide",
            @"mod_joy": @"Joystick Boost", @"mod_joy_desc": @"Augmente la réponse du joystick",
            @"set_dodge_chance": @"Chance Dodge", @"set_dodge_react": @"Temps de réaction",
            @"set_dodge_dist": @"Distance Dodge", @"set_dodge_strength": @"Force Dodge",
            @"set_dodge_cd": @"Cooldown Dodge", @"set_dodge_team": @"Ignorer alliés",
            @"set_aim_chance": @"Chance Aim", @"set_aim_react": @"Réaction Aim",
            @"set_aim_strength": @"Force Aim", @"set_aim_smooth": @"Fluidité",
            @"set_aim_lead": @"Prédiction", @"set_aim_fov": @"FOV Aim",
            @"set_aim_fire": @"Auto tir", @"set_cross_size": @"Taille réticule",
            @"set_cross_opacity": @"Opacité réticule", @"set_esp_opacity": @"Opacité ESP",
            @"set_esp_dist": @"Afficher distance", @"set_trail_opacity": @"Opacité indicateur",
            @"set_strafe_speed": @"Vitesse strafe", @"set_tap_delay": @"Délai tap",
            @"set_joy_mult": @"Multiplicateur joystick", @"set_language": @"Langue",
            @"set_theme": @"Thème", @"set_gui_scale": @"Échelle GUI",
            @"set_gui_opacity": @"Opacité GUI", @"set_reset": @"Tout réinitialiser",
            @"theme_purple": @"Violet Rouge", @"theme_midnight": @"Midnight",
            @"theme_crimson": @"Crimson", @"theme_toxic": @"Toxic", @"theme_mono": @"Mono",
            @"lang_en": @"English", @"lang_de": @"Deutsch", @"lang_ru": @"Русский",
            @"lang_es": @"Español", @"lang_fr": @"Français",
            @"unit_pct": @"%", @"unit_ms": @" ms", @"settings_for": @"RÉGLAGES",
            @"reset_confirm": @"Réinitialiser tout ?", @"yes": @"Oui", @"no": @"Non",
            @"dodge_chance_desc": @"Probabilité d'esquiver",
            @"dodge_react_desc": @"Délai avant l'esquive",
            @"dodge_dist_desc": @"Longueur du swipe",
            @"dodge_strength_desc": @"Vitesse et force du swipe",
            @"dodge_cd_desc": @"Temps minimum entre esquives",
            @"dodge_team_desc": @"Ne jamais esquiver les alliés",
            @"aim_chance_desc": @"Probabilité de correction",
            @"aim_react_desc": @"Délai avant correction",
            @"aim_strength_desc": @"Force d'attraction vers la cible",
            @"aim_smooth_desc": @"Bas = fluide, haut = direct",
            @"aim_lead_desc": @"Prédire le mouvement ennemi",
            @"aim_fov_desc": @"Rayon de détection au centre",
            @"aim_fire_desc": @"Relâcher le tir automatiquement"
        }
    };
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *saved = [ud stringForKey:@"jk_lang"];
    if (saved && gLangs[saved]) gLangCode = saved;
}

static NSString *L(NSString *key) {
    NSDictionary *d = gLangs[gLangCode] ?: gLangs[@"en"];
    NSString *s = d[key];
    if (!s) s = gLangs[@"en"][key];
    return s ?: key;
}

#pragma mark - Theme

@interface JKTheme : NSObject
@property (nonatomic, strong) UIColor *bg, *panel, *panel2, *card, *accent, *accent2, *text, *sub, *border, *track, *danger, *ok;
+ (instancetype)themeWithKey:(NSString *)key;
@end

@implementation JKTheme
+ (instancetype)themeWithKey:(NSString *)key {
    JKTheme *t = [JKTheme new];
    if ([key isEqualToString:@"midnight"]) {
        t.bg = jkHex(0x050914, 1); t.panel = jkHex(0x0B1326, 0.96); t.panel2 = jkHex(0x111D38, 0.96);
        t.card = jkHex(0x162444, 0.92); t.accent = jkHex(0x3A86FF, 1); t.accent2 = jkHex(0x00D4FF, 1);
        t.text = jkHex(0xFFFFFF, 1); t.sub = jkHex(0x93A6C9, 1); t.border = jkHex(0x22365F, 1);
        t.track = jkHex(0x1B2D52, 1); t.danger = jkHex(0xFF4D6D, 1); t.ok = jkHex(0x2EE6A6, 1);
    } else if ([key isEqualToString:@"crimson"]) {
        t.bg = jkHex(0x0D0406, 1); t.panel = jkHex(0x1A080D, 0.96); t.panel2 = jkHex(0x260C14, 0.96);
        t.card = jkHex(0x35101B, 0.92); t.accent = jkHex(0xFF2E63, 1); t.accent2 = jkHex(0xFF7B54, 1);
        t.text = jkHex(0xFFFFFF, 1); t.sub = jkHex(0xC99AA6, 1); t.border = jkHex(0x4A1A29, 1);
        t.track = jkHex(0x33121D, 1); t.danger = jkHex(0xFF4D6D, 1); t.ok = jkHex(0x4DFFB8, 1);
    } else if ([key isEqualToString:@"toxic"]) {
        t.bg = jkHex(0x050C07, 1); t.panel = jkHex(0x0B1A0F, 0.96); t.panel2 = jkHex(0x102615, 0.96);
        t.card = jkHex(0x16331D, 0.92); t.accent = jkHex(0x39FF88, 1); t.accent2 = jkHex(0xB6FF39, 1);
        t.text = jkHex(0xFFFFFF, 1); t.sub = jkHex(0x97C9A5, 1); t.border = jkHex(0x234A2D, 1);
        t.track = jkHex(0x17331F, 1); t.danger = jkHex(0xFF4D6D, 1); t.ok = jkHex(0x39FF88, 1);
    } else if ([key isEqualToString:@"mono"]) {
        t.bg = jkHex(0x08080A, 1); t.panel = jkHex(0x121216, 0.96); t.panel2 = jkHex(0x1B1B21, 0.96);
        t.card = jkHex(0x23232B, 0.92); t.accent = jkHex(0xFFFFFF, 1); t.accent2 = jkHex(0xBFBFD0, 1);
        t.text = jkHex(0xFFFFFF, 1); t.sub = jkHex(0xA5A5B5, 1); t.border = jkHex(0x34343F, 1);
        t.track = jkHex(0x24242C, 1); t.danger = jkHex(0xFF5C6C, 1); t.ok = jkHex(0x7CFFB2, 1);
    } else {
        t.bg = jkHex(0x09060F, 1); t.panel = jkHex(0x130D1E, 0.96); t.panel2 = jkHex(0x1B122B, 0.96);
        t.card = jkHex(0x241738, 0.92); t.accent = jkHex(0x9B4DFF, 1); t.accent2 = jkHex(0xFF2E63, 1);
        t.text = jkHex(0xFFFFFF, 1); t.sub = jkHex(0xA69BB8, 1); t.border = jkHex(0x33234D, 1);
        t.track = jkHex(0x271A3D, 1); t.danger = jkHex(0xFF3B5C, 1); t.ok = jkHex(0x4DFFB8, 1);
    }
    return t;
}
@end

#pragma mark - Touch Engine (IOHID)

typedef struct __IOHIDEventSystemClient *IOHIDEventSystemClientRef;
typedef struct __IOHIDEvent *IOHIDEventRef;

static IOHIDEventSystemClientRef (*pClientCreate)(CFAllocatorRef);
static void (*pClientSchedule)(IOHIDEventSystemClientRef, CFRunLoopRef, CFStringRef);
static void (*pClientDispatch)(IOHIDEventSystemClientRef, IOHIDEventRef);
static IOHIDEventRef (*pFingerEvent)(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t, double, double, double, double, double, uint32_t, uint32_t, uint32_t);
static void (*pEventSetInteger)(IOHIDEventRef, uint32_t, int64_t);
static CFTypeRef (*pEventGetType)(IOHIDEventRef);

static IOHIDEventSystemClientRef gHIDClient;
static uint32_t gTouchId = 0;

static void jkInitHID(void) {
    if (gHIDClient) return;
    void *h = dlopen("/System/Library/PrivateFrameworks/IOKit.framework/IOKit", RTLD_LAZY);
    if (!h) return;
    pClientCreate = dlsym(h, "IOHIDEventSystemClientCreate");
    pClientSchedule = dlsym(h, "IOHIDEventSystemClientScheduleWithRunLoop");
    pClientDispatch = dlsym(h, "IOHIDEventSystemClientDispatchEvent");
    pFingerEvent = dlsym(h, "IOHIDEventCreateDigitizerFingerEvent");
    pEventSetInteger = dlsym(h, "IOHIDEventSetIntegerValue");
    if (!pClientCreate || !pClientDispatch || !pFingerEvent) return;
    gHIDClient = pClientCreate(kCFAllocatorDefault);
    if (gHIDClient && pClientSchedule) {
        pClientSchedule(gHIDClient, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
    }
}

static void jkSendFinger(CGFloat nx, CGFloat ny, uint32_t mask) {
    jkInitHID();
    if (!gHIDClient || !pFingerEvent || !pClientDispatch) return;
    CGSize s = UIScreen.mainScreen.bounds.size;
    CGFloat scale = UIScreen.mainScreen.scale;
    double x = nx * s.width * scale;
    double y = ny * s.height * scale;
    uint32_t ident = (gTouchId % 4) + 1;
    uint64_t ts = mach_absolute_time();
    IOHIDEventRef ev = pFingerEvent(kCFAllocatorDefault, ts, 0, ident, mask, x, y, 0, 1.0, 0, 0, 0, 0);
    if (ev) {
        if (pEventSetInteger) {
            // kIOHIDEventFieldDigitizerIsDisplayIntegrated = 0x000B0000? skip
        }
        pClientDispatch(gHIDClient, ev);
        CFRelease(ev);
    }
}

static void jkTouchDown(CGFloat nx, CGFloat ny) {
    jkSendFinger(nx, ny, 0x1 | 0x2 | 0x4);
}
static void jkTouchMove(CGFloat nx, CGFloat ny) {
    jkSendFinger(nx, ny, 0x4);
}
static void jkTouchUp(CGFloat nx, CGFloat ny) {
    jkSendFinger(nx, ny, 0x0);
}

static void jkSwipe(CGFloat x1, CGFloat y1, CGFloat x2, CGFloat y2, NSTimeInterval dur) {
    jkTouchDown(x1, y1);
    int steps = 6;
    for (int i = 1; i <= steps; i++) {
        CGFloat t = (CGFloat)i / steps;
        CGFloat x = x1 + (x2 - x1) * t;
        CGFloat y = y1 + (y2 - y1) * t;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(dur * t * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            jkTouchMove(x, y);
        });
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(dur * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        jkTouchUp(x2, y2);
    });
}

#pragma mark - Settings & Modules

typedef NS_ENUM(NSInteger, JKSettingType) {
    JKSettingTypeToggle,
    JKSettingTypeSlider,
    JKSettingTypeChoice
};

@interface JKSetting : NSObject
@property (nonatomic, copy) NSString *key;
@property (nonatomic, copy) NSString *titleKey;
@property (nonatomic, copy) NSString *descKey;
@property (nonatomic, assign) JKSettingType type;
@property (nonatomic, assign) CGFloat minValue, maxValue, value;
@property (nonatomic, assign) BOOL boolValue;
@property (nonatomic, strong) NSArray<NSString *> *choices;
@property (nonatomic, copy) NSString *choiceValue;
@property (nonatomic, copy) NSString *unit;
@end
@implementation JKSetting
@end

@interface JKModule : NSObject
@property (nonatomic, copy) NSString *key;
@property (nonatomic, copy) NSString *titleKey;
@property (nonatomic, copy) NSString *descKey;
@property (nonatomic, copy) NSString *iconName;
@property (nonatomic, copy) NSString *category;
@property (nonatomic, assign) BOOL enabled;
@property (nonatomic, strong) NSMutableArray<JKSetting *> *settings;
@end
@implementation JKModule
@end

@interface JKStore : NSObject
@property (nonatomic, strong) NSMutableArray<JKModule *> *modules;
@property (nonatomic, copy) NSString *themeKey;
@property (nonatomic, assign) CGFloat guiScale;
@property (nonatomic, assign) CGFloat guiOpacity;
@property (nonatomic, strong) JKTheme *theme;
+ (instancetype)shared;
- (void)load;
- (void)save;
- (JKModule *)moduleWithKey:(NSString *)key;
- (JKSetting *)settingInModule:(JKModule *)m key:(NSString *)key;
- (JKSetting *)settingByKey:(NSString *)key;
- (CGFloat)valFor:(NSString *)settingKey;
- (BOOL)boolFor:(NSString *)settingKey;
- (void)setLang:(NSString *)code;
- (void)setTheme:(NSString *)key;
- (void)resetAll;
- (NSArray<JKModule *> *)modulesInCategory:(NSString *)cat;
@end

@implementation JKStore

+ (instancetype)shared {
    static JKStore *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [JKStore new]; [s load]; });
    return s;
}

- (JKSetting *)mkSlider:(NSString *)key title:(NSString *)tk desc:(NSString *)dk min:(CGFloat)mn max:(CGFloat)mx def:(CGFloat)def unit:(NSString *)unit {
    JKSetting *s = [JKSetting new];
    s.key = key; s.titleKey = tk; s.descKey = dk; s.type = JKSettingTypeSlider;
    s.minValue = mn; s.maxValue = mx; s.value = def; s.unit = unit;
    return s;
}
- (JKSetting *)mkToggle:(NSString *)key title:(NSString *)tk desc:(NSString *)dk def:(BOOL)def {
    JKSetting *s = [JKSetting new];
    s.key = key; s.titleKey = tk; s.descKey = dk; s.type = JKSettingTypeToggle; s.boolValue = def;
    return s;
}
- (JKSetting *)mkChoice:(NSString *)key title:(NSString *)tk desc:(NSString *)dk choices:(NSArray<NSString *> *)ch def:(NSString *)def {
    JKSetting *s = [JKSetting new];
    s.key = key; s.titleKey = tk; s.descKey = dk; s.type = JKSettingTypeChoice; s.choices = ch; s.choiceValue = def;
    return s;
}

- (void)load {
    self.modules = [NSMutableArray new];
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    self.themeKey = [ud stringForKey:@"jk_theme"] ?: @"purple";
    self.guiScale = [ud objectForKey:@"jk_scale"] ? [ud doubleForKey:@"jk_scale"] : 1.0;
    self.guiOpacity = [ud objectForKey:@"jk_opacity"] ? [ud doubleForKey:@"jk_opacity"] : 0.98;
    self.theme = [JKTheme themeWithKey:self.themeKey];

    // Auto Dodge
    JKModule *dodge = [JKModule new];
    dodge.key = @"autododge"; dodge.titleKey = @"mod_autododge"; dodge.descKey = @"mod_autododge_desc";
    dodge.iconName = @"shield.lefthalf.filled"; dodge.category = @"combat"; dodge.enabled = YES;
    dodge.settings = [@[
        [self mkSlider:@"dodge_chance" title:@"set_dodge_chance" desc:@"dodge_chance_desc" min:0 max:100 def:100 unit:@"%"],
        [self mkSlider:@"dodge_react" title:@"set_dodge_react" desc:@"dodge_react_desc" min:0 max:300 def:0 unit:@" ms"],
        [self mkSlider:@"dodge_dist" title:@"set_dodge_dist" desc:@"dodge_dist_desc" min:10 max:100 def:65 unit:@"%"],
        [self mkSlider:@"dodge_strength" title:@"set_dodge_strength" desc:@"dodge_strength_desc" min:0 max:100 def:85 unit:@"%"],
        [self mkSlider:@"dodge_cd" title:@"set_dodge_cd" desc:@"dodge_cd_desc" min:0 max:500 def:80 unit:@" ms"],
        [self mkToggle:@"dodge_team" title:@"set_dodge_team" desc:@"dodge_team_desc" def:YES]
    ] mutableCopy];
    [self.modules addObject:dodge];

    // Smart Aim
    JKModule *aim = [JKModule new];
    aim.key = @"smartaim"; aim.titleKey = @"mod_smartaim"; aim.descKey = @"mod_smartaim_desc";
    aim.iconName = @"scope"; aim.category = @"combat"; aim.enabled = YES;
    aim.settings = [@[
        [self mkSlider:@"aim_chance" title:@"set_aim_chance" desc:@"aim_chance_desc" min:0 max:100 def:100 unit:@"%"],
        [self mkSlider:@"aim_react" title:@"set_aim_react" desc:@"aim_react_desc" min:0 max:300 def:0 unit:@" ms"],
        [self mkSlider:@"aim_strength" title:@"set_aim_strength" desc:@"aim_strength_desc" min:0 max:100 def:95 unit:@"%"],
        [self mkSlider:@"aim_smooth" title:@"set_aim_smooth" desc:@"aim_smooth_desc" min:0 max:100 def:70 unit:@"%"],
        [self mkSlider:@"aim_lead" title:@"set_aim_lead" desc:@"aim_lead_desc" min:0 max:100 def:45 unit:@"%"],
        [self mkSlider:@"aim_fov" title:@"set_aim_fov" desc:@"aim_fov_desc" min:10 max:100 def:80 unit:@"%"],
        [self mkToggle:@"aim_fire" title:@"set_aim_fire" desc:@"aim_fire_desc" def:YES]
    ] mutableCopy];
    [self.modules addObject:aim];

    // Visual
    JKModule *cross = [JKModule new];
    cross.key = @"crosshair"; cross.titleKey = @"mod_crosshair"; cross.descKey = @"mod_crosshair_desc";
    cross.iconName = @"plus"; cross.category = @"visual"; cross.enabled = YES;
    cross.settings = [@[
        [self mkSlider:@"cross_size" title:@"set_cross_size" desc:@"" min:10 max:100 def:45 unit:@"%"],
        [self mkSlider:@"cross_opacity" title:@"set_cross_opacity" desc:@"" min:10 max:100 def:90 unit:@"%"]
    ] mutableCopy];
    [self.modules addObject:cross];

    JKModule *esp = [JKModule new];
    esp.key = @"esp"; esp.titleKey = @"mod_esp"; esp.descKey = @"mod_esp_desc";
    esp.iconName = @"viewfinder"; esp.category = @"visual"; esp.enabled = YES;
    esp.settings = [@[
        [self mkSlider:@"esp_opacity" title:@"set_esp_opacity" desc:@"" min:10 max:100 def:80 unit:@"%"],
        [self mkToggle:@"esp_dist" title:@"set_esp_dist" desc:@"" def:YES]
    ] mutableCopy];
    [self.modules addObject:esp];

    JKModule *trail = [JKModule new];
    trail.key = @"trail"; trail.titleKey = @"mod_trail"; trail.descKey = @"mod_trail_desc";
    trail.iconName = @"wind"; trail.category = @"visual"; trail.enabled = YES;
    trail.settings = [@[
        [self mkSlider:@"trail_opacity" title:@"set_trail_opacity" desc:@"" min:10 max:100 def:85 unit:@"%"]
    ] mutableCopy];
    [self.modules addObject:trail];

    // Utility
    JKModule *strafe = [JKModule new];
    strafe.key = @"strafe"; strafe.titleKey = @"mod_strafe"; strafe.descKey = @"mod_strafe_desc";
    strafe.iconName = @"arrow.left.arrow.right"; strafe.category = @"utility"; strafe.enabled = NO;
    strafe.settings = [@[
        [self mkSlider:@"strafe_speed" title:@"set_strafe_speed" desc:@"" min:10 max:100 def:55 unit:@"%"]
    ] mutableCopy];
    [self.modules addObject:strafe];

    JKModule *tap = [JKModule new];
    tap.key = @"tap"; tap.titleKey = @"mod_tap"; tap.descKey = @"mod_tap_desc";
    tap.iconName = @"hand.tap"; tap.category = @"utility"; tap.enabled = NO;
    tap.settings = [@[
        [self mkSlider:@"tap_delay" title:@"set_tap_delay" desc:@"" min:0 max:150 def:0 unit:@" ms"]
    ] mutableCopy];
    [self.modules addObject:tap];

    JKModule *joy = [JKModule new];
    joy.key = @"joy"; joy.titleKey = @"mod_joy"; joy.descKey = @"mod_joy_desc";
    joy.iconName = @"gamecontroller"; joy.category = @"utility"; joy.enabled = NO;
    joy.settings = [@[
        [self mkSlider:@"joy_mult" title:@"set_joy_mult" desc:@"" min:50 max:150 def:100 unit:@"%"]
    ] mutableCopy];
    [self.modules addObject:joy];

    // Settings pseudo-module (in Settings tab)
    JKModule *cfg = [JKModule new];
    cfg.key = @"config"; cfg.titleKey = @"tab_settings"; cfg.descKey = @"";
    cfg.iconName = @"gearshape"; cfg.category = @"settings"; cfg.enabled = YES;
    cfg.settings = [@[
        [self mkChoice:@"language" title:@"set_language" desc:@"" choices:@[@"en",@"de",@"ru",@"es",@"fr"] def:gLangCode],
        [self mkChoice:@"theme" title:@"set_theme" desc:@"" choices:@[@"purple",@"midnight",@"crimson",@"toxic",@"mono"] def:self.themeKey],
        [self mkSlider:@"gui_scale" title:@"set_gui_scale" desc:@"" min:70 max:120 def:self.guiScale*100 unit:@"%"],
        [self mkSlider:@"gui_opacity" title:@"set_gui_opacity" desc:@"" min:50 max:100 def:self.guiOpacity*100 unit:@"%"]
    ] mutableCopy];
    [self.modules addObject:cfg];

    // Apply saved values
    for (JKModule *m in self.modules) {
        for (JKSetting *s in m.settings) {
            NSString *k = [@"jk_" stringByAppendingString:s.key];
            if (s.type == JKSettingTypeSlider) {
                if ([ud objectForKey:k]) s.value = [ud doubleForKey:k];
            } else if (s.type == JKSettingTypeToggle) {
                if ([ud objectForKey:k]) s.boolValue = [ud boolForKey:k];
            } else if (s.type == JKSettingTypeChoice) {
                NSString *v = [ud stringForKey:k];
                if (v) s.choiceValue = v;
            }
        }
    }
    if (gLangs[cfg.settings[0].choiceValue]) {
        gLangCode = cfg.settings[0].choiceValue;
    }
}

- (void)save {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    for (JKModule *m in self.modules) {
        for (JKSetting *s in m.settings) {
            NSString *k = [@"jk_" stringByAppendingString:s.key];
            if (s.type == JKSettingTypeSlider) [ud setDouble:s.value forKey:k];
            else if (s.type == JKSettingTypeToggle) [ud setBool:s.boolValue forKey:k];
            else if (s.type == JKSettingTypeChoice) [ud setObject:s.choiceValue forKey:k];
        }
    }
    [ud setObject:gLangCode forKey:@"jk_lang"];
    [ud setObject:self.themeKey forKey:@"jk_theme"];
    [ud setDouble:self.guiScale forKey:@"jk_scale"];
    [ud setDouble:self.guiOpacity forKey:@"jk_opacity"];
    [ud synchronize];
}

- (JKModule *)moduleWithKey:(NSString *)key {
    for (JKModule *m in self.modules) if ([m.key isEqualToString:key]) return m;
    return nil;
}
- (JKSetting *)settingInModule:(JKModule *)m key:(NSString *)key {
    for (JKSetting *s in m.settings) if ([s.key isEqualToString:key]) return s;
    return nil;
}
- (JKSetting *)settingByKey:(NSString *)key {
    for (JKModule *m in self.modules) {
        for (JKSetting *s in m.settings) {
            if ([s.key isEqualToString:key]) return s;
        }
    }
    return nil;
}
- (CGFloat)valFor:(NSString *)settingKey {
    JKSetting *s = [self settingByKey:settingKey];
    return s ? s.value : 0;
}
- (BOOL)boolFor:(NSString *)settingKey {
    JKSetting *s = [self settingByKey:settingKey];
    return s ? s.boolValue : NO;
}
- (JKModule *)modWithKey:(NSString *)key {
    return [self moduleWithKey:key];
}
- (void)setLang:(NSString *)code {
    if (!gLangs[code]) return;
    gLangCode = code;
    JKSetting *s = [self settingByKey:@"language"];
    if (s) s.choiceValue = code;
    [self save];
}
- (void)setTheme:(NSString *)key {
    self.themeKey = key;
    self.theme = [JKTheme themeWithKey:key];
    JKSetting *s = [self settingByKey:@"theme"];
    if (s) s.choiceValue = key;
    [self save];
}
- (void)resetAll {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    for (NSString *k in [ud dictionaryRepresentation].allKeys) {
        if ([k hasPrefix:@"jk_"]) [ud removeObjectForKey:k];
    }
    [ud synchronize];
    [self load];
}
- (NSArray<JKModule *> *)modulesInCategory:(NSString *)cat {
    NSMutableArray *a = [NSMutableArray new];
    for (JKModule *m in self.modules) {
        if ([m.category isEqualToString:cat]) [a addObject:m];
    }
    return a;
}
@end

#pragma mark - Engine

@interface JKEngine : NSObject
@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic, strong) NSArray<NSValue *> *enemies; // normalized CGPoint (0..1)
@property (nonatomic, strong) NSArray<NSValue *> *threats;
@property (nonatomic, assign) CFTimeInterval lastAim, lastDodge, lastScan;
@property (nonatomic, assign) CGPoint lastEnemyPoint;
@property (nonatomic, assign) CGPoint dodgeFlash;
@property (nonatomic, assign) CFTimeInterval dodgeFlashUntil;
@property (nonatomic, assign) BOOL hasLastEnemy;
+ (instancetype)shared;
- (void)start;
- (void)scanAndAct:(CADisplayLink *)link;
- (UIImage *)snapshot;
@end

@implementation JKEngine

+ (instancetype)shared {
    static JKEngine *e;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ e = [JKEngine new]; });
    return e;
}

- (void)start {
    if (self.link) return;
    self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(scanAndAct:)];
    self.link.preferredFramesPerSecond = 30;
    [self.link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (UIImage *)snapshot {
    UIWindow *win = nil;
    for (UIWindow *w in UIApplication.sharedApplication.windows) {
        if (w.windowLevel == UIWindowLevelNormal && w.isKeyWindow) { win = w; break; }
    }
    if (!win) {
        for (UIWindow *w in UIApplication.sharedApplication.windows) {
            if (w.windowLevel < UIWindowLevelAlert) { win = w; break; }
        }
    }
    if (!win) return nil;
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat defaultFormat];
    fmt.scale = 0.25;
    UIGraphicsImageRenderer *ren = [[UIGraphicsImageRenderer alloc] initWithSize:win.bounds.size format:fmt];
    return [ren imageWithActions:^(UIGraphicsImageRendererContext * _Nonnull ctx) {
        [win drawViewHierarchyInRect:win.bounds afterScreenUpdates:NO];
    }];
}

- (void)scanAndAct:(CADisplayLink *)link {
    JKStore *st = [JKStore shared];
    JKModule *dodgeM = [st moduleWithKey:@"autododge"];
    JKModule *aimM = [st moduleWithKey:@"smartaim"];
    JKModule *crossM = [st moduleWithKey:@"crosshair"];
    JKModule *espM = [st moduleWithKey:@"esp"];

    if (!dodgeM.enabled && !aimM.enabled && !crossM.enabled && !espM.enabled) {
        self.enemies = @[];
        self.threats = @[];
        return;
    }

    CFTimeInterval now = CACurrentMediaTime();
    if (now - self.lastScan < 0.08) return;
    self.lastScan = now;

    UIImage *img = [self snapshot];
    if (!img) return;
    CGImageRef cg = img.CGImage;
    size_t w = CGImageGetWidth(cg), h = CGImageGetHeight(cg);
    if (w == 0 || h == 0) return;

    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    uint8_t *buf = calloc(w * h * 4, 1);
    CGContextRef ctx = CGBitmapContextCreate(buf, w, h, 8, w * 4, cs, kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGContextDrawImage(ctx, CGRectMake(0, 0, w, h), cg);
    CGContextRelease(ctx);
    CGColorSpaceRelease(cs);

    // Find red clusters (enemy healthbars/shots). Teammates are blue/green.
    NSMutableArray<NSValue *> *found = [NSMutableArray new];
    NSMutableArray<NSValue *> *reds = [NSMutableArray new];
    int gridW = 24, gridH = 24;
    float cellW = (float)w / gridW;
    float cellH = (float)h / gridH;
    int counts[24][24];
    memset(counts, 0, sizeof(counts));

    for (int y = 0; y < (int)h; y += 2) {
        for (int x = 0; x < (int)w; x += 2) {
            uint8_t *p = buf + (y * w + x) * 4;
            int r = p[0], g = p[1], b = p[2];
            if (r > 185 && g < 80 && b < 85) {
                int gx = (int)(x / cellW), gy = (int)(y / cellH);
                if (gx >= 0 && gx < gridW && gy >= 0 && gy < gridH) counts[gy][gx]++;
            }
        }
    }
    free(buf);

    for (int gy = 0; gy < gridH; gy++) {
        for (int gx = 0; gx < gridW; gx++) {
            if (counts[gy][gx] >= 3) {
                CGFloat nx = ((gx + 0.5) / gridW);
                CGFloat ny = ((gy + 0.5) / gridH);
                [found addObject:[NSValue valueWithCGPoint:CGPointMake(nx, ny)]];
            }
        }
    }

    self.enemies = found;

    CGSize screen = UIScreen.mainScreen.bounds.size;

    // Auto Dodge logic
    if (dodgeM.enabled && found.count > 0) {
        CGFloat cd = [st valFor:@"dodge_cd"] / 1000.0;
        if (now - self.lastDodge >= cd) {
            // Any enemy cluster near player center -> dodge away
            CGPoint center = CGPointMake(0.5, 0.5);
            CGPoint best = CGPointZero;
            CGFloat bestDist = 999;
            for (NSValue *v in found) {
                CGPoint p = v.CGPointValue;
                // threats are usually close to center or moving fast; approximate by proximity
                CGFloat d = hypot(p.x - center.x, p.y - center.y);
                if (d < bestDist) { bestDist = d; best = p; }
            }
            if (bestDist < 0.22) {
                CGFloat chance = [st valFor:@"dodge_chance"] / 100.0;
                if (chance >= 1.0 || ((CGFloat)arc4random_uniform(100) / 100.0) <= chance) {
                    CGFloat react = [st valFor:@"dodge_react"] / 1000.0;
                    CGFloat dist = [st valFor:@"dodge_dist"] / 100.0;
                    CGFloat strength = [st valFor:@"dodge_strength"] / 100.0;
                    self.lastDodge = now;
                    self.dodgeFlash = best;
                    self.dodgeFlashUntil = now + 0.25;

                    // Direction: away from threat
                    CGFloat dx = 0.5 - best.x;
                    CGFloat dy = 0.5 - best.y;
                    CGFloat len = hypot(dx, dy);
                    if (len < 0.01) { dx = 0.2; dy = -0.1; len = hypot(dx, dy); }
                    dx /= len; dy /= len;

                    // Left joystick origin (bottom-left)
                    CGFloat jx = 0.16, jy = 0.80;
                    CGFloat radius = 0.11 * dist;
                    CGFloat tx = jx + dx * radius;
                    CGFloat ty = jy + dy * radius;
                    NSTimeInterval dur = 0.16 - 0.10 * strength;
                    if (dur < 0.03) dur = 0.03;

                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(react * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        jkSwipe(jx, jy, tx, ty, dur);
                    });
                }
            }
        }
    }

    // Smart Aim logic
    if (aimM.enabled && found.count > 0) {
        CGFloat react = [st valFor:@"aim_react"] / 1000.0;
        CGFloat fov = [st valFor:@"aim_fov"] / 100.0;
        CGFloat chance = [st valFor:@"aim_chance"] / 100.0;
        BOOL autoFire = [st boolFor:@"aim_fire"];
        CGFloat strength = [st valFor:@"aim_strength"] / 100.0;
        CGFloat smooth = [st valFor:@"aim_smooth"] / 100.0;
        CGFloat lead = [st valFor:@"aim_lead"] / 100.0;

        if (now - self.lastAim >= MAX(0.08, react) && autoFire) {
            CGPoint best = CGPointZero;
            CGFloat bestScore = 999;
            for (NSValue *v in found) {
                CGPoint p = v.CGPointValue;
                CGFloat d = hypot(p.x - 0.5, p.y - 0.5);
                if (d < fov * 0.45 && d < bestScore) {
                    bestScore = d; best = p;
                }
            }
            if (bestScore < 999) {
                if (chance >= 1.0 || ((CGFloat)arc4random_uniform(100) / 100.0) <= chance) {
                    self.lastAim = now;
                    CGPoint aimPoint = best;
                    if (lead > 0 && self.hasLastEnemy) {
                        CGFloat lx = best.x + (best.x - self.lastEnemyPoint.x) * lead * 4.0;
                        CGFloat ly = best.y + (best.y - self.lastEnemyPoint.y) * lead * 4.0;
                        aimPoint = CGPointMake(jkClamp(lx, 0, 1), jkClamp(ly, 0, 1));
                    }
                    self.lastEnemyPoint = best;
                    self.hasLastEnemy = YES;

                    CGFloat jx = 0.82, jy = 0.80; // right joystick origin
                    CGFloat dx = aimPoint.x - jx;
                    CGFloat dy = aimPoint.y - jy;
                    CGFloat len = hypot(dx, dy);
                    if (len < 0.01) len = 1;
                    dx /= len; dy /= len;
                    CGFloat radius = 0.12 * (0.4 + 0.6 * strength);
                    CGFloat tx = jx + dx * radius;
                    CGFloat ty = jy + dy * radius;
                    NSTimeInterval dur = 0.14 - 0.09 * smooth;
                    if (dur < 0.04) dur = 0.04;

                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(react * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        jkSwipe(jx, jy, tx, ty, dur);
                    });
                }
            }
        }
    }
}
@end

#pragma mark - Toggle View

@interface JKToggleView : UIView
@property (nonatomic, assign) BOOL on;
@property (nonatomic, copy) void (^onChange)(BOOL);
@property (nonatomic, strong) JKTheme *theme;
@end

@implementation JKToggleView
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap)];
        [self addGestureRecognizer:tap];
    }
    return self;
}
- (void)tap {
    self.on = !self.on;
    [self setNeedsDisplay];
    if (self.onChange) self.onChange(self.on);
}
- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGRect r = self.bounds;
    CGFloat h = r.size.height;
    CGFloat w = r.size.width;
    CGFloat radius = h / 2.0;
    UIColor *track = self.on ? self.theme.accent : self.theme.track;
    CGContextSetFillColorWithColor(ctx, track.CGColor);
    UIBezierPath *bp = [UIBezierPath bezierPathWithRoundedRect:r cornerRadius:radius];
    [bp fill];

    if (self.on) {
        CGContextSetFillColorWithColor(ctx, self.theme.accent2.CGColor);
        UIBezierPath *inner = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(r, 2, 2) cornerRadius:radius-2];
        inner.lineWidth = 1;
        [self.theme.accent2 setStroke];
        [inner stroke];
    }

    CGFloat knobD = h - 6;
    CGFloat knobX = self.on ? (w - knobD - 3) : 3;
    CGRect knobRect = CGRectMake(knobX, 3, knobD, knobD);
    CGContextSetFillColorWithColor(ctx, [UIColor whiteColor].CGColor);
    CGContextFillEllipseInRect(ctx, knobRect);
    CGContextSetShadowWithColor(ctx, CGSizeMake(0, 1), 2, [UIColor colorWithWhite:0 alpha:0.4].CGColor);
    CGContextFillEllipseInRect(ctx, knobRect);
}
@end

#pragma mark - Slider View

@interface JKSliderView : UIView
@property (nonatomic, assign) CGFloat minValue, maxValue, value;
@property (nonatomic, copy) void (^onChange)(CGFloat);
@property (nonatomic, strong) JKTheme *theme;
@property (nonatomic, copy) NSString *unit;
@property (nonatomic, strong) UILabel *valueLabel;
@end

@implementation JKSliderView
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.valueLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        self.valueLabel.font = [UIFont boldSystemFontOfSize:13];
        self.valueLabel.textAlignment = NSTextAlignmentRight;
        [self addSubview:self.valueLabel];
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    self.valueLabel.frame = CGRectMake(self.bounds.size.width - 76, 0, 70, 18);
}
- (void)setValue:(CGFloat)value {
    _value = jkClamp(value, self.minValue, self.maxValue);
    [self updateLabel];
    [self setNeedsDisplay];
}
- (void)updateLabel {
    if (self.unit && [self.unit containsString:@"ms"]) {
        self.valueLabel.text = [NSString stringWithFormat:@"%.0f%@", self.value, self.unit];
    } else {
        self.valueLabel.text = [NSString stringWithFormat:@"%.0f%@", self.value, self.unit ?: @"%"];
    }
    self.valueLabel.textColor = self.theme.sub;
}
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self handle:touches];
}
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self handle:touches];
}
- (void)handle:(NSSet<UITouch *> *)touches {
    UITouch *t = [touches anyObject];
    CGPoint p = [t locationInView:self];
    CGFloat barX = 0;
    CGFloat barW = self.bounds.size.width - 86;
    CGFloat pct = jkClamp((p.x - barX) / barW, 0, 1);
    CGFloat v = self.minValue + pct * (self.maxValue - self.minValue);
    self.value = v;
    if (self.onChange) self.onChange(v);
}
- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat barX = 0;
    CGFloat barW = self.bounds.size.width - 86;
    CGFloat barH = 10;
    CGFloat barY = self.bounds.size.height / 2 - barH / 2;
    CGRect bar = CGRectMake(barX, barY, barW, barH);

    CGContextSetFillColorWithColor(ctx, self.theme.track.CGColor);
    UIBezierPath *track = [UIBezierPath bezierPathWithRoundedRect:bar cornerRadius:barH/2];
    [track fill];

    CGFloat pct = (self.maxValue > self.minValue) ? ((self.value - self.minValue) / (self.maxValue - self.minValue)) : 0;
    CGRect fillRect = CGRectMake(barX, barY, barW * pct, barH);
    CGContextSetFillColorWithColor(ctx, self.theme.accent.CGColor);
    UIBezierPath *fill = [UIBezierPath bezierPathWithRoundedRect:fillRect cornerRadius:barH/2];
    [fill fill];

    CGFloat knobD = 20;
    CGFloat knobX = barX + barW * pct - knobD/2;
    CGRect knob = CGRectMake(knobX, barY + barH/2 - knobD/2, knobD, knobD);
    CGContextSetFillColorWithColor(ctx, [UIColor whiteColor].CGColor);
    CGContextFillEllipseInRect(ctx, knob);
    CGContextSetStrokeColorWithColor(ctx, self.theme.accent.CGColor);
    CGContextSetLineWidth(ctx, 2);
    CGContextStrokeEllipseInRect(ctx, CGRectInset(knob, 1, 1));
    [self updateLabel];
}
@end

#pragma mark - Module Card

@interface JKModuleCard : UIView
@property (nonatomic, strong) JKModule *module;
@property (nonatomic, strong) JKTheme *theme;
@property (nonatomic, assign) BOOL selected;
@property (nonatomic, copy) void (^onSelect)(JKModule *);
@property (nonatomic, strong) JKToggleView *toggle;
@end

@implementation JKModuleCard
- (instancetype)initWithModule:(JKModule *)m theme:(JKTheme *)t {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.module = m;
        self.theme = t;
        self.backgroundColor = t.card;
        self.layer.cornerRadius = 14;
        self.layer.borderWidth = 1;
        self.layer.borderColor = t.border.CGColor;

        UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:m.iconName]];
        icon.tintColor = t.accent;
        icon.frame = CGRectMake(14, 14, 22, 22);
        icon.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:icon];

        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(46, 10, 200, 20)];
        title.text = L(m.titleKey);
        title.font = [UIFont boldSystemFontOfSize:14];
        title.textColor = t.text;
        title.backgroundColor = [UIColor clearColor];
        [self addSubview:title];

        UILabel *sub = [[UILabel alloc] initWithFrame:CGRectMake(46, 30, 200, 16)];
        sub.text = m.enabled ? L(@"on") : L(@"off");
        sub.font = [UIFont systemFontOfSize:11];
        sub.textColor = m.enabled ? t.ok : t.sub;
        sub.backgroundColor = [UIColor clearColor];
        [self addSubview:sub];

        self.toggle = [[JKToggleView alloc] initWithFrame:CGRectMake(0, 0, 48, 26)];
        self.toggle.on = m.enabled;
        self.toggle.theme = t;
        self.toggle.onChange = ^(BOOL on) {
            m.enabled = on;
            sub.text = on ? L(@"on") : L(@"off");
            sub.textColor = on ? t.ok : t.sub;
        };
        [self addSubview:self.toggle];

        self.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(selectSelf)];
        [self addGestureRecognizer:tap];
    }
    return self;
}
- (void)selectSelf {
    if (self.onSelect) self.onSelect(self.module);
}
- (void)layoutSubviews {
    [super layoutSubviews];
    self.toggle.frame = CGRectMake(self.bounds.size.width - 62, (self.bounds.size.height - 26)/2, 48, 26);
}
- (void)setSelected:(BOOL)selected {
    _selected = selected;
    self.layer.borderColor = selected ? self.theme.accent.CGColor : self.theme.border.CGColor;
    self.layer.borderWidth = selected ? 1.5 : 1;
}
@end

#pragma mark - Main GUI Controller

@interface JKMenuView : UIView
@property (nonatomic, strong) JKStore *store;
@property (nonatomic, copy) NSString *tab;
@property (nonatomic, strong) JKModule *selectedModule;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) UIView *content;
@property (nonatomic, strong) UIView *settingsPane;
@property (nonatomic, strong) UIButton *reopenBtn;
@property (nonatomic, copy) void (^onClose)(void);
@end

@implementation JKMenuView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.store = [JKStore shared];
        self.tab = @"combat";
        self.selectedModule = [self.store moduleWithKey:@"autododge"];
        self.backgroundColor = [UIColor clearColor];
        [self setup];
        [self rebuild];
    }
    return self;
}

- (void)setup {
    self.panel = [[UIView alloc] initWithFrame:CGRectZero];
    self.panel.backgroundColor = self.store.theme.panel;
    self.panel.layer.cornerRadius = 20;
    self.panel.layer.borderWidth = 1.2;
    self.panel.layer.borderColor = self.store.theme.border.CGColor;
    self.panel.clipsToBounds = YES;
    [self addSubview:self.panel];

    self.reopenBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.reopenBtn setTitle:@"JK" forState:UIControlStateNormal];
    [self.reopenBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.reopenBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    self.reopenBtn.backgroundColor = self.store.theme.panel2;
    self.reopenBtn.layer.cornerRadius = 14;
    self.reopenBtn.layer.borderWidth = 1;
    self.reopenBtn.layer.borderColor = self.store.theme.accent.CGColor;
    [self.reopenBtn addTarget:self action:@selector(openPanel) forControlEvents:UIControlEventTouchUpInside];
    self.reopenBtn.hidden = YES;
    [self addSubview:self.reopenBtn];

    UITapGestureRecognizer *tapBg = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openPanel)];
    [self.reopenBtn addGestureRecognizer:tapBg];
}

- (void)openPanel {
    self.panel.hidden = NO;
    self.reopenBtn.hidden = YES;
    [self rebuild];
}

- (void)closePanel {
    self.panel.hidden = YES;
    self.reopenBtn.hidden = NO;
    if (self.onClose) self.onClose();
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGSize sz = self.bounds.size;
    CGFloat scale = self.store.guiScale;
    CGFloat maxW = MIN(sz.width * 0.92, 1120);
    CGFloat maxH = MIN(sz.height * 0.80, 720);
    CGFloat w = maxW * MIN(scale, 1.1);
    CGFloat h = maxH * MIN(scale, 1.1);
    if (w > sz.width - 20) w = sz.width - 20;
    if (h > sz.height - 40) h = sz.height - 40;
    self.panel.frame = CGRectMake((sz.width - w)/2, (sz.height - h)/2, w, h);

    self.reopenBtn.frame = CGRectMake((sz.width - 54)/2, 14, 54, 32);
}

- (void)rebuild {
    for (UIView *v in self.panel.subviews) [v removeFromSuperview];
    JKTheme *t = self.store.theme;
    self.panel.backgroundColor = t.panel;
    self.panel.layer.borderColor = t.border.CGColor;
    self.panel.alpha = self.store.guiOpacity;

    CGFloat W = self.panel.bounds.size.width;
    CGFloat H = self.panel.bounds.size.height;
    if (W < 10) return;

    // Header
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, 64)];
    header.backgroundColor = t.panel2;
    [self.panel addSubview:header];

    UILabel *logo = [[UILabel alloc] initWithFrame:CGRectMake(20, 16, 42, 32)];
    logo.text = @"JK";
    logo.font = [UIFont boldSystemFontOfSize:24];
    logo.textColor = t.accent2;
    [header addSubview:logo];

    UILabel *name = [[UILabel alloc] initWithFrame:CGRectMake(66, 12, 200, 24)];
    name.text = L(@"app_name");
    name.font = [UIFont boldSystemFontOfSize:20];
    name.textColor = t.text;
    [header addSubview:name];

    UILabel *tag = [[UILabel alloc] initWithFrame:CGRectMake(66, 35, 200, 16)];
    tag.text = L(@"tagline");
    tag.font = [UIFont systemFontOfSize:11];
    tag.textColor = t.sub;
    [header addSubview:tag];

    // Search bar
    UITextField *search = [[UITextField alloc] initWithFrame:CGRectMake(300, 16, MIN(340, W * 0.38), 34)];
    search.placeholder = L(@"search");
    search.backgroundColor = t.bg;
    search.layer.cornerRadius = 10;
    search.layer.borderWidth = 1;
    search.layer.borderColor = t.border.CGColor;
    search.textColor = t.text;
    search.attributedPlaceholder = [[NSAttributedString alloc] initWithString:L(@"search") attributes:@{NSForegroundColorAttributeName: t.sub}];
    search.leftView = [[UIView alloc] initWithFrame:CGRectMake(0,0,10,34)];
    search.leftViewMode = UITextFieldViewModeAlways;
    search.font = [UIFont systemFontOfSize:13];
    [header addSubview:search];

    // Close button
    UIButton *close = [UIButton buttonWithType:UIButtonTypeCustom];
    close.frame = CGRectMake(W - 48, 18, 30, 30);
    close.backgroundColor = t.danger;
    close.layer.cornerRadius = 15;
    [close setTitle:@"×" forState:UIControlStateNormal];
    [close setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    close.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [close addTarget:self action:@selector(closePanel) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:close];

    // Tabs
    NSArray *tabs = @[@"main", @"combat", @"visual", @"utility", @"settings"];
    CGFloat tabY = 64, tabH = 44;
    CGFloat tabW = W / tabs.count;
    for (NSInteger i = 0; i < tabs.count; i++) {
        NSString *tk = tabs[i];
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(i * tabW, tabY, tabW, tabH);
        [b setTitle:L([@"tab_" stringByAppendingString:tk]) forState:UIControlStateNormal];
        [b setTitleColor:[self.tab isEqualToString:tk] ? t.accent : t.sub forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont boldSystemFontOfSize:13];
        b.tag = i;
        [b addTarget:self action:@selector(tabTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.panel addSubview:b];
        if ([self.tab isEqualToString:tk]) {
            UIView *line = [[UIView alloc] initWithFrame:CGRectMake(i * tabW + 14, tabY + tabH - 3, tabW - 28, 3)];
            line.backgroundColor = t.accent;
            [self.panel addSubview:line];
        }
    }

    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(0, tabY + tabH, W, 1)];
    sep.backgroundColor = t.border;
    [self.panel addSubview:sep];

    // Content split: left modules (62%), right settings (38%)
    CGFloat contentY = tabY + tabH + 1;
    CGFloat contentH = H - contentY;
    CGFloat leftW = W * 0.62;

    UIScrollView *leftScroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, contentY, leftW, contentH)];
    leftScroll.backgroundColor = [UIColor clearColor];
    [self.panel addSubview:leftScroll];

    UIView *rightPane = [[UIView alloc] initWithFrame:CGRectMake(leftW, contentY, W - leftW, contentH)];
    rightPane.backgroundColor = t.panel2;
    [self.panel addSubview:rightPane];

    // Build module grid
    NSArray<JKModule *> *mods = [self.store modulesInCategory:self.tab];
    if ([self.tab isEqualToString:@"settings"]) {
        mods = @[];
    }
    CGFloat pad = 14;
    CGFloat cardW = (leftW - pad * 3) / 2;
    CGFloat cardH = 64;
    CGFloat curY = pad;

    UILabel *feat = [[UILabel alloc] initWithFrame:CGRectMake(pad, 2, leftW - pad*2, 16)];
    feat.text = [NSString stringWithFormat:@"%@ / %ld", L(@"features"), (long)mods.count];
    feat.font = [UIFont boldSystemFontOfSize:11];
    feat.textColor = t.sub;
    [leftScroll addSubview:feat];
    curY += 20;

    for (NSInteger i = 0; i < mods.count; i++) {
        JKModule *m = mods[i];
        int col = i % 2;
        int row = i / 2;
        CGFloat x = pad + col * (cardW + pad);
        CGFloat y = curY + row * (cardH + pad);
        JKModuleCard *card = [[JKModuleCard alloc] initWithModule:m theme:t];
        card.frame = CGRectMake(x, y, cardW, cardH);
        card.selected = (self.selectedModule == m);
        __weak typeof(self) weakSelf = self;
        card.onSelect = ^(JKModule *mod) {
            weakSelf.selectedModule = mod;
            [weakSelf rebuild];
        };
        [leftScroll addSubview:card];
    }
    NSInteger rows = (mods.count + 1) / 2;
    leftScroll.contentSize = CGSizeMake(leftW, curY + rows * (cardH + pad) + 30);

    // Build right settings pane
    UIView *rp = [self buildSettingsPaneForModule:self.selectedModule width:(W - leftW) height:contentH];
    [rightPane addSubview:rp];
}

- (UIView *)buildSettingsPaneForModule:(JKModule *)mod width:(CGFloat)w height:(CGFloat)h {
    JKTheme *t = self.store.theme;
    UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, h)];
    v.backgroundColor = [UIColor clearColor];

    if (!mod) {
        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 40, w - 32, 60)];
        lbl.text = L(@"select_mod");
        lbl.textColor = t.sub;
        lbl.font = [UIFont systemFontOfSize:13];
        lbl.numberOfLines = 0;
        [v addSubview:lbl];
        return v;
    }

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(16, 14, w - 32, 24)];
    title.text = L(mod.titleKey);
    title.font = [UIFont boldSystemFontOfSize:18];
    title.textColor = t.text;
    [v addSubview:title];

    UILabel *desc = [[UILabel alloc] initWithFrame:CGRectMake(16, 38, w - 32, 30)];
    desc.text = L(mod.descKey);
    desc.font = [UIFont systemFontOfSize:11];
    desc.textColor = t.sub;
    desc.numberOfLines = 2;
    [v addSubview:desc];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 74, w, h - 74)];
    scroll.backgroundColor = [UIColor clearColor];
    [v addSubview:scroll];

    CGFloat y = 4;
    for (JKSetting *s in mod.settings) {
        UIView *row = [[UIView alloc] initWithFrame:CGRectMake(12, y, w - 24, 62)];
        row.backgroundColor = t.card;
        row.layer.cornerRadius = 12;
        [scroll addSubview:row];

        UILabel *st = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, w - 120, 18)];
        st.text = L(s.titleKey);
        st.font = [UIFont boldSystemFontOfSize:13];
        st.textColor = t.text;
        [row addSubview:st];

        UILabel *sd = [[UILabel alloc] initWithFrame:CGRectMake(12, 25, w - 120, 14)];
        sd.text = L(s.descKey);
        sd.font = [UIFont systemFontOfSize:10];
        sd.textColor = t.sub;
        [row addSubview:sd];

        if (s.type == JKSettingTypeToggle) {
            JKToggleView *tg = [[JKToggleView alloc] initWithFrame:CGRectMake(w - 24 - 48 - 12, 18, 48, 26)];
            tg.theme = t;
            tg.on = s.boolValue;
            tg.onChange = ^(BOOL on) {
                s.boolValue = on;
                [[JKStore shared] save];
            };
            [row addSubview:tg];
        } else if (s.type == JKSettingTypeSlider) {
            JKSliderView *sl = [[JKSliderView alloc] initWithFrame:CGRectMake(12, 38, w - 24 - 24, 20)];
            sl.theme = t;
            sl.minValue = s.minValue;
            sl.maxValue = s.maxValue;
            sl.value = s.value;
            sl.unit = s.unit;
            sl.onChange = ^(CGFloat val) {
                s.value = val;
                [[JKStore shared] save];
                if ([s.key isEqualToString:@"gui_scale"]) {
                    [JKStore shared].guiScale = val / 100.0;
                    [[JKStore shared] save];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        UIView *root = self;
                        while (root.superview) root = root.superview;
                        [root setNeedsLayout];
                        [self rebuild];
                    });
                } else if ([s.key isEqualToString:@"gui_opacity"]) {
                    [JKStore shared].guiOpacity = val / 100.0;
                    self.panel.alpha = [JKStore shared].guiOpacity;
                }
            };
            [row addSubview:sl];
        } else if (s.type == JKSettingTypeChoice) {
            CGFloat segW = (w - 24 - 24) / s.choices.count;
            for (NSInteger i = 0; i < s.choices.count; i++) {
                NSString *ch = s.choices[i];
                UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
                b.frame = CGRectMake(12 + i * segW, 38, segW - 4, 20);
                b.tag = i;
                NSString *disp = ch;
                if ([s.key isEqualToString:@"language"]) disp = L([@"lang_" stringByAppendingString:ch]);
                else if ([s.key isEqualToString:@"theme"]) disp = L([@"theme_" stringByAppendingString:ch]);
                [b setTitle:disp forState:UIControlStateNormal];
                [b setTitleColor:[s.choiceValue isEqualToString:ch] ? t.accent : t.sub forState:UIControlStateNormal];
                b.titleLabel.font = [UIFont boldSystemFontOfSize:10];
                b.backgroundColor = [s.choiceValue isEqualToString:ch] ? t.bg : t.track;
                b.layer.cornerRadius = 8;
                [b addTarget:self action:@selector(choiceTapped:) forControlEvents:UIControlEventTouchUpInside];
                objc_setAssociatedObject(b, @"setting", s, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                [row addSubview:b];
            }
        }

        y += 62 + 8;
    }
    scroll.contentSize = CGSizeMake(w, y + 10);
    return v;
}

- (void)choiceTapped:(UIButton *)b {
    JKSetting *s = objc_getAssociatedObject(b, @"setting");
    if (!s) return;
    NSString *ch = s.choices[b.tag];
    s.choiceValue = ch;
    if ([s.key isEqualToString:@"language"]) {
        [[JKStore shared] setLang:ch];
        [self rebuild];
    } else if ([s.key isEqualToString:@"theme"]) {
        [[JKStore shared] setTheme:ch];
        [self rebuild];
    }
}

- (void)tabTapped:(UIButton *)b {
    NSArray *tabs = @[@"main", @"combat", @"visual", @"utility", @"settings"];
    self.tab = tabs[b.tag];
    if ([self.tab isEqualToString:@"settings"]) {
        self.selectedModule = nil;
    } else {
        NSArray *mods = [self.store modulesInCategory:self.tab];
        if (mods.count > 0) self.selectedModule = mods[0];
    }
    [self rebuild];
}
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    if (!self.panel.hidden) {
        CGPoint p = [self.panel convertPoint:point fromView:self];
        if ([self.panel pointInside:p withEvent:event]) return [self.panel hitTest:p withEvent:event];
        return nil;
    }
    CGPoint p = [self.reopenBtn convertPoint:point fromView:self];
    if ([self.reopenBtn pointInside:p withEvent:event]) return [self.reopenBtn hitTest:p withEvent:event];
    return nil;
}
@end

#pragma mark - Overlay Window

@interface JKOverlayWindow : UIWindow
@end
@implementation JKOverlayWindow
@end

static JKMenuView *gMenuView;
static JKOverlayWindow *gWindow;

static void jkSetupOverlay(void) {
    if (gWindow) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindowScene *ws = nil;
        for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
            if (sc.activationState == UISceneActivationStateForegroundActive && [sc isKindOfClass:[UIWindowScene class]]) {
                ws = (UIWindowScene *)sc;
                break;
            }
        }
        if (!ws) return;

        gWindow = [[JKOverlayWindow alloc] initWithWindowScene:ws];
        gWindow.frame = UIScreen.mainScreen.bounds;
        gWindow.windowLevel = UIWindowLevelAlert + 500;
        gWindow.backgroundColor = [UIColor clearColor];
        gWindow.hidden = NO;

        UIViewController *vc = [UIViewController new];
        vc.view.backgroundColor = [UIColor clearColor];
        gWindow.rootViewController = vc;

        gMenuView = [[JKMenuView alloc] initWithFrame:gWindow.bounds];
        gMenuView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [vc.view addSubview:gMenuView];

        [[JKEngine shared] start];
    });
}

__attribute__((constructor))
static void jkInit(void) {
    jkInitLangs();
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidFinishLaunchingNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification * _Nonnull note) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                jkSetupOverlay();
            });
        }];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            jkSetupOverlay();
        });
    });
}
