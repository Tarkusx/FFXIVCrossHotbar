-- FFXIVCrossHotbar/locales/frFR.lua
-- French localization for FFXIVCrossHotbar
-- Version: 3.2.0 - Enhanced with custom borders and decorations

local L = {};

-- Main Settings Panel
L["SETTINGS_TITLE"] = "Paramètres FFXIV Cross Hotbar";
L["TAB_MAIN"] = "Principal";
L["TAB_HUD"] = "Interface";
L["TAB_LABEL"] = "Étiquettes";
L["TAB_VISUAL"] = "Visuel";
L["TAB_KEYBINDING"] = "Raccourcis";

-- Main Tab
L["INITIALIZE_KEYS"] = "Initialiser les Touches";
L["INIT_KEYS_DESC"] = "Pour les nouveaux utilisateurs, cliquez ici pour configurer les raccourcis clavier.\nUtilisez ensuite un logiciel pour mapper les boutons correspondants sur votre manette.\nShift+1-8 correspond au changement entre les pages 1 à 8.";
L["OPTION_SET_HUD_KEYBINDING"] = "Définir les Raccourcis d'Interface";

-- Keybinding Tab
L["KEYBINDING_DESC_1"] = "A\nLB\nLT\nRT\nLT + RT\nRB\nRB + (X,Y,B,A,Croix Dir.)\nRB + LB";
L["KEYBINDING_DESC_1R"] = "Saut\nCibler Ennemi le Plus Proche\nActiver Barre Gauche\nActiver Barre Droite\nActiver Barre Spéciale\nModificateur de Page\nChanger vers Pages 1-8\nActiver/Désactiver Course Auto";
L["KEYBINDING_DESC_2"] = "[INTERFACE]\n\nX\nY\nB\nCroix Dir. Gauche\nCroix Dir. Haut\nCroix Dir. Droite\nCroix Dir. Bas";
L["KEYBINDING_DESC_2R"] = "\n\nCibler Allié le Plus Proche\nBasculer Carte du Monde\nBasculer Menu de Jeu\nBasculer Journal des Quêtes\nBasculer Feuille de Personnage\nOuvrir Tous les Sacs\nBasculer Grimoire";

-- Control Buttons
L["CLOSE"] = "Fermer";
L["RESET"] = "Réinitialiser";

-- Section Headers
L["HEADER_GLOBAL"] = "Paramètres Globaux";
L["HEADER_BUTTON"] = "Paramètres des Boutons";
L["HEADER_BAR"] = "Paramètres des Barres";
L["HEADER_LABEL"] = "Paramètres des Étiquettes";
L["HEADER_INDICATOR"] = "Indicateur de Page";
L["HEADER_SEPARATOR"] = "Séparateur";
L["HEADER_BUTTON_VISUAL"] = "Visuels des Boutons";
L["HEADER_DECORATIONS"] = "Décorations";

-- Global Settings
L["OPTION_GLOBAL_SCALE"] = "Échelle Globale";
L["OPTION_VERTICAL_POS"] = "Position Verticale";
L["OPTION_HORIZONTAL_POS"] = "Position Horizontale";

-- Button Settings
L["OPTION_BUTTON_SIZE"] = "Taille des Boutons";
L["OPTION_BUTTON_SPACING"] = "Espacement des Boutons";
L["OPTION_INNER_SPACING"] = "Espacement Interne";
L["OPTION_GROUP_OFFSET"] = "Décalage de Groupe";

-- Bar Settings
L["OPTION_BAR_SPACING"] = "Espacement des Barres";
L["OPTION_ACTIVE_SCALE"] = "Échelle Active";
L["OPTION_INACTIVE_SCALE"] = "Échelle Inactive";

-- Label Settings
L["OPTION_SHOW_LABELS"] = "Afficher les Étiquettes";
L["OPTION_LABEL_Y_OFFSET"] = "Décalage Y des Étiquettes";
L["OPTION_LABEL_FONT_SIZE"] = "Taille de Police des Étiquettes";

-- Page Indicator Settings
L["OPTION_SHOW_INDICATOR"] = "Afficher l'Indicateur";
L["OPTION_INDICATOR_X"] = "Décalage X de l'Indicateur";
L["OPTION_INDICATOR_Y"] = "Décalage Y de l'Indicateur";

-- Separator Settings
L["OPTION_SHOW_SEPARATOR"] = "Afficher le Séparateur";
L["OPTION_SEPARATOR_WIDTH"] = "Largeur du Séparateur";
L["OPTION_SEPARATOR_HEIGHT"] = "Hauteur du Séparateur";

-- NEW: Button Visual Settings
L["OPTION_SHOW_BORDERS"] = "Afficher les Bordures";
L["OPTION_SHOW_MASKS"] = "Afficher les Masques";
L["OPTION_BORDER_ALPHA"] = "Transparence Bordures";
L["OPTION_MASK_ALPHA"] = "Transparence Masques";

-- NEW: Decoration Settings
L["OPTION_SHOW_DECORATIONS"] = "Afficher les Décorations";
L["OPTION_SHOW_LEFT_DECORATION"] = "Afficher Décoration Gauche";
L["OPTION_SHOW_RIGHT_DECORATION"] = "Afficher Décoration Droite";
L["OPTION_DECORATION_ALPHA"] = "Transparence Décorations";
L["OPTION_DECORATION_Y_OFFSET"] = "Décalage Y Décorations";

-- Page Indicator Prefix
L["INDICATOR_PREFIX"] = "SET";

-- Assign to global variable
FFXIV_CP_LOCALS = L;