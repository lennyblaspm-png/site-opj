-- ============================================================================
-- CODE PÉNAL — Paris 93 RP
-- ----------------------------------------------------------------------------
-- Le Procureur de la République (automatisé, bot Discord) suit chaque
-- procédure ouverte dans CHEOPS, vérifie les actes obligatoires, fixe la
-- peine, indique aux agents comment l'exécuter puis clôture le dossier.
--
-- Durée de prison : 1 an ferme = 24 minutes en jeu (1 mois = 2 min).
-- La durée réelle en jeu est indiquée entre parenthèses.
--
-- Classes :
--   Contravention : amende seule, pas de garde à vue.
--   Délit         : amende + prison possible, garde à vue autorisée.
--   Crime         : amende + prison obligatoire, garde à vue obligatoire.
--
-- Actes obligatoires dans la procédure CHEOPS (champ « actes ») :
--   PVI = PV d'interpellation · PVG = PV de garde à vue (notification de placement)
--   PVA = PV d'audition
--   Par défaut : contravention et délit mineur (moins de 2 ans de prison) = aucun :
--   l'agent applique directement le barème (amende par facture, prison) ;
--   délit majeur (2 ans de prison ou plus) et crime = PVI + PVG + PVA.
--   Certains délits graves sont désignés délits majeurs quelle que soit la peine (MAJOR_ACTS en 6e paramètre).
--   Pour une exception, passer la liste en 6e paramètre : { "PVI" }.
--
-- Infraction(article, classe, titre, description, { sanctions } [, { actes }])
-- ============================================================================

local CT, AFD, DL, CR = "Contravention", "Amende Forfaitaire Délictuelle", "Délit", "Crime"
local MAJOR_OFFENCE_MONTHS = 24   -- délit majeur : 2 ans de prison ou plus
-- Pièces des délits majeurs et des crimes : PV d'interpellation, PV de garde à vue, PV d'audition.
local MAJOR_ACTS = { "PVI", "PVG", "PVA" }

-- "2 ans et 6 mois de prison (1 h)" -> 30 ; "1 ans et 6 mois de prison" -> 18 ; sans prison -> nil
local function PrisonMonths(sanctions)
    for _, sanction in ipairs(sanctions) do
        if sanction:find("prison", 1, true) then
            local years = tonumber(sanction:match("(%d+) ans?")) or 0
            local months = tonumber(sanction:match("(%d+) mois")) or 0
            return years * 12 + months
        end
    end
    return nil
end

local function DefaultActs(class, sanctions)
    if class == CT then return {} end
    if class == CR then return MAJOR_ACTS end

    local months = PrisonMonths(sanctions)
    if months and months >= MAJOR_OFFENCE_MONTHS then return MAJOR_ACTS end
    return {}
end

local function Infraction(article, class, title, description, sanctions, acts)
    return {
        article = article,
        class = class,
        title = title,
        description = description,
        sanctions = sanctions,
        actes = acts or DefaultActs(class, sanctions)
    }
end

-- Catégories d'armes, ajoutées à la description des articles ARM (mêmes définitions que dans thx_procureur/llm.lua).
local CAT_A = " Catégorie A : arme automatique, pistolet-mitrailleur automatique, fusil d’assaut capable de tirer en rafale, mitrailleuse, grenade, mine, bombe ou engin incendiaire comme un cocktail Molotov."
local CAT_B = " Catégorie B : pistolet ou revolver, fusil à pompe, carabine classée B, arme à impulsion électrique à distance ou aérosol lacrymogène de plus de 100 mL."
local CAT_C = " Catégorie C : fusil de chasse classé C."
local CAT_D = " Catégorie D : toutes les armes blanches (couteaux, machettes...)."

Config.LawCodes = Config.LawCodes or {}

Config.LawCodes[#Config.LawCodes + 1] = {
    id = "penal",
    title = "Codes pénaux",
    icon = "fas fa-gavel",
    description = "Infractions, peines et actes de procédure obligatoires.",
    categories = {
        -- ====================================================================
        {
            id = "penal_vie",
            title = "Atteintes à la vie",
            icon = "fas fa-skull",
            description = "Homicides, tentatives et comportements ayant entraîné ou pu entraîner la mort.",
            articles = {
                Infraction("VIE-001", CR, "Assassinat", "Tuer volontairement une personne après avoir pris cette décision à l’avance ou en lui tendant un guet-apens.", { "150 000 € d'amende", "4 ans et 6 mois de prison (1 h 48)", "Saisie des armes" }, MAJOR_ACTS),
                Infraction("VIE-002", DL, "Atteinte à l'intégrité d'un cadavre", "Endommager ou mutiler volontairement le corps d’une personne décédée.", { "22 500 € d'amende", "11 mois de prison (22 min)" }, { "PVI" }),
                Infraction("VIE-003", CR, "Complicité d'assassinat", "Aider volontairement une personne à préparer ou à commettre un assassinat, ou lui donner l’ordre ou les instructions pour le commettre.", { "110 000 € d'amende", "3 ans et 2 mois de prison (1 h 16)", "Saisie des armes" }, MAJOR_ACTS),
                Infraction("VIE-004", CR, "Complicité de meurtre", "Aider, fournir des moyens ou faciliter sciemment la commission d'un meurtre.", { "75 000 € d'amende", "3 ans et 6 mois de prison (1 h 24)" }, MAJOR_ACTS),
                Infraction("VIE-005", CR, "Empoisonnement", "Administrer une substance de nature à entraîner la mort.", { "112 500 € d'amende", "4 ans de prison (1 h 36)" }, MAJOR_ACTS),
                Infraction("VIE-006", DL, "Homicide involontaire", "Causer la mort par maladresse, imprudence, négligence ou manquement à une obligation de sécurité.", { "37 500 € d'amende", "1 ans et 8 mois de prison (40 min)" }, MAJOR_ACTS),
                Infraction("VIE-007", DL, "Homicide involontaire aggravé", "Homicide involontaire commis sous alcool, stupéfiants, sans permis ou avec délit de fuite.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)", "Retrait du permis" }, MAJOR_ACTS),
                Infraction("VIE-008", DL, "Instigation à l’assassinat non suivie d’effet", "Proposer de l’argent ou un autre avantage à une personne pour qu’elle commette un assassinat, sans que le crime soit commis ni tenté.", { "75 000 € d'amende", "2 ans et 6 mois de prison (1 h)", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("VIE-009", CR, "Meurtre", "Donner volontairement la mort à une personne.", { "112 500 € d'amende", "4 ans de prison (1 h 36)" }, MAJOR_ACTS),
                Infraction("VIE-010", CR, "Meurtre d’une personne dépositaire de l’autorité publique", "Tuer volontairement un policier ou un gendarme dans l’exercice ou en raison de ses fonctions, lorsque sa qualité est apparente ou connue de l’auteur.", { "150 000 € d'amende", "5 ans de prison (2 h)", "Saisie des biens" }, MAJOR_ACTS),
                Infraction("VIE-011", CR, "Meurtre precede, accompagne ou suivi d'un autre crime", "Tuer volontairement une personne avant, pendant ou après la commission d’un autre crime, par exemple le meurtre d’une seconde victime.", { "150 000 € d'amende", "5 ans de prison (2 h)", "Saisie des biens" }, MAJOR_ACTS),
                Infraction("VIE-012", DL, "Mise en danger de la vie d'autrui", "Exposer directement autrui à un risque immédiat de mort ou de blessure grave par violation délibérée d'une règle de sécurité.", { "15 000 € d'amende", "8 mois de prison (16 min)" }, { "PVI" }),
                Infraction("VIE-013", DL, "Non-assistance à personne en danger", "S'abstenir volontairement de porter secours à une personne en péril alors qu'il était possible de le faire sans risque.", { "11 250 € d'amende", "6 mois de prison (12 min)" }, { "PVI" }),
                Infraction("VIE-014", DL, "Provocation au suicide suivie d'effet", "Inciter une personne à se suicider, lorsque cette incitation est suivie d’un suicide ou d’une tentative de suicide.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)" }, { "PVI" }),
                Infraction("VIE-015", DL, "Recel du cadavre d'une personne victime d'homicide ou de violences entraînant la mort sans intention de la donner", "Cacher le corps d’une personne en sachant qu’elle a été victime d’un homicide ou qu’elle est décédée à la suite de violences.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)" }, MAJOR_ACTS),
                Infraction("VIE-016", CR, "Tentative de meurtre sur personne dépositaire de l’autorité publique", "Tenter de tuer volontairement un policier ou un gendarme dans l’exercice ou en raison de ses fonctions, lorsque sa qualité est apparente ou connue de l’auteur.", { "75 000 € d'amende", "3 ans de prison (1 h 12)" }, MAJOR_ACTS),
            }
        },
        -- ====================================================================
        {
            id = "penal_integrite",
            title = "Atteintes à l'intégrité physique",
            icon = "fas fa-user-injured",
            description = "Violences, coups et blessures, actes de torture et administration de substances.",
            articles = {
                Infraction("INT-001", DL, "Administration de substance nuisible", "Administrer volontairement à une personne une substance que l’on sait nuisible et porter ainsi atteinte à sa santé physique ou psychique.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)" }, { "PVI" }),
                Infraction("INT-002", CT, "Blessures involontaires avec incapacité", "Hors accident de la route, blesser une personne par imprudence ou négligence et lui causer une incapacité", { "3 750 € d'amende" }),
                Infraction("INT-003", CT, "Blessures involontaires n'ayant pas entraîné d'incapacité", "Hors accident de la route, blesser une personne par imprudence ou négligence sans lui causer d’incapacité", { "2 750 € d'amende" }),
                Infraction("INT-004", CR, "Torture et actes de barbarie", "Infliger volontairement à une personne des souffrances physiques ou psychologiques d’une gravité extrême.", { "112 500 € d'amende", "4 ans de prison (1 h 36)" }, MAJOR_ACTS),
                Infraction("INT-005", DL, "Violence aggravée par deux circonstances", "Violence aggravée avec deux des circonstances suivantes : victime particulièrement vulnérable, victime protégée en raison de ses fonctions ; violences en réunion ; préméditation ou guet-apens ; usage ou menace d’une arme ; dissimulation volontaire de tout ou partie du visage pour éviter d’être identifié ; état d’ivresse manifeste ou emprise manifeste de stupéfiants ; personne dépositaire de l'autorité publique.", { "42 750 € d'amende", "1 ans et 4 mois de prison (32 min)" }, MAJOR_ACTS),
                Infraction("INT-006", DL, "Violence avec préméditation ou guet-apens", "Commettre des violences décidées à l’avance ou attendre la victime pour l’attaquer.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)" }, MAJOR_ACTS),
                Infraction("INT-007", DL, "Violence avec usage ou menace d'une arme ", "Commettre des violences en utilisant une arme ou en menaçant de s’en servir.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Saisie de l'arme" }, MAJOR_ACTS),
                Infraction("INT-008", DL, "Violence commise en réunion", "Commettre des violences à plusieurs, en tant qu’auteurs ou complices.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)" }, { "PVI" }),
                Infraction("INT-009", CT, "Violence n'ayant entraîné aucune incapacité", "Commettre volontairement un acte de violence, comme une gifle ou une bousculade, sans causer d’incapacité.", { "1 750 € d'amende" }),
                Infraction("INT-010", DL, "Violence suivie de mutilation ou infirmité permanente", "Commettre des violences qui causent la perte d’une partie du corps ou une atteinte permanente, comme la perte de la vue.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)" }, MAJOR_ACTS),
                Infraction("INT-011", DL, "Violence suivie d'incapacité", "Commettre volontairement un acte de violence qui entraîne une incapacité chez la victime.", { "7 500 € d'amende", "6 mois de prison (12 min)" }, { "PVI" }),
                Infraction("INT-012", CR, "Violences ayant entraîné la mort sans intention", "Commettre volontairement des violences qui causent la mort de la victime, sans avoir voulu la tuer.", { "75 000 € d'amende", "3 ans de prison (1 h 12)" }, MAJOR_ACTS),
                Infraction("INT-013", DL, "Violences conjugales ou intrafamiliales", "Commettre des violences sur son partenaire, son ancien partenaire ou un membre de sa famille.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)", "Interdiction de contact" }, { "PVI" }),
                Infraction("INT-014", DL, "Violence sur une personne dépositaire de l'autorité publique", "Commettre volontairement des violences sur une personne dépositaire de l’autorité publique, comme un policier ou un gendarme, dans l’exercice ou en raison de ses fonctions.", { "30 000 € d'amende", "1 ans et 6 mois de prison (36 min)" }, MAJOR_ACTS),
                Infraction("INT-015", DL, "Violences sur personne vulnérable", "Commettre des violences sur une personne dont la vulnérabilité particulière, liée par exemple à son âge, à une maladie ou à un handicap, est visible ou connue de l’auteur.", { "27 000 € d'amende", "1 ans et 3 mois de prison (30 min)" }, { "PVI" })
            }
        },
        -- ====================================================================
        {
            id = "penal_liberte",
            title = "Liberté, dignité et vie privée",
            icon = "fas fa-user-lock",
            description = "Séquestrations, menaces, harcèlement, atteintes sexuelles, injures et vie privée.",
            articles = {
                Infraction("LIB-001", DL, "Abus de faiblesse", "Profiter de l'état de vulnérabilité d'une personne pour obtenir un acte ou un bien.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Restitution des biens" }, { "PVI" }),
                Infraction("LIB-002", CR, "Agression sexuelle", "Imposer un acte à caractère sexuel par violence, contrainte, menace ou surprise.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)" }, { "PVI" }),
                Infraction("LIB-003", CR, "Arrestation, enlèvement, séquestration ou détention arbitraire", "Retenir ou détenir une personne contre sa volonté.", { "45 000 € d'amende", "2 ans de prison (48 min)" }, MAJOR_ACTS),
                Infraction("LIB-004", CR, "Arrestation, enlèvement, séquestration ou détention arbitraire d'otage pour assurer la fuite ou l'impunité d'auteur de crime ou délit", "Retenir une ou plusieurs personnes pour aider l’auteur ou son complice à s’enfuir ou à échapper aux poursuites.", { "90 000 € d'amende", "3 ans et 6 mois de prison (1 h 24)" }, MAJOR_ACTS),
                Infraction("LIB-005", CR, "Arrestation, enlèvement, séquestration ou détention arbitraire d'otage pour obtenir l'exécution d'un ordre ou d'une condition", "Retenir une personne pour obtenir que quelqu’un fasse quelque chose, par exemple qu’il verse une rançon.", { "120 000 € d'amende", "4 ans de prison (1 h 36)" }, MAJOR_ACTS),
                Infraction("LIB-006", DL, "Arrestation, enlèvement, séquestration ou détention arbitraire suivi d'une libération", "Retenir une personne contre sa volonté pendant moins d'une heure, sans violences.", { "18 000 € d'amende", "11 mois de prison (22 min)" }, MAJOR_ACTS),
                Infraction("LIB-007", DL, "Atteinte à la vie privée", "Capter, enregistrer ou diffuser les paroles ou l'image d'une personne dans un lieu privé sans son accord.", { "12 000 € d'amende", "5 mois de prison (10 min)", "Saisie du matériel" }, { "PVI" }),
                Infraction("LIB-008", DL, "Chantage", "Obtenir un avantage en menaçant de révéler des faits portant atteinte à l'honneur d'une personne.", { "22 500 € d'amende", "11 mois de prison (22 min)" }, { "PVI" }),
                Infraction("LIB-009", DL, "Diffamation", "Alléguer publiquement un fait précis portant atteinte à l'honneur d'une personne sans pouvoir l'établir.", { "7 500 € d'amende" }, { "PVI" }),
                Infraction("LIB-010", DL, "Discrimination", "Refuser un service, un bien ou un emploi à une personne en raison d'un critère discriminatoire.", { "15 000 € d'amende", "Fermeture administrative possible" }, { "PVI" }),
                Infraction("LIB-011", DL, "Exhibition sexuelle", "Exposer volontairement sa nudité ou un acte sexuel à la vue d'autrui dans un lieu public.", { "7 500 € d'amende", "3 mois de prison (6 min)" }, { "PVI" }),
                Infraction("LIB-012", DL, "Harcèlement", "Imposer de façon répétée des propos ou comportements dégradant les conditions de vie d'une personne.", { "12 000 € d'amende", "6 mois de prison (12 min)", "Interdiction de contact" }, { "PVI" }),
                Infraction("LIB-013", DL, "Harcèlement sexuel", "Imposer de façon répétée des propos ou comportements à connotation sexuelle.", { "18 000 € d'amende", "10 mois de prison (20 min)" }, { "PVI" }),
                Infraction("LIB-014", DL, "Injure à caractère discriminatoire", "Injurier une personne en raison de son origine, sa religion, son sexe, son orientation ou son handicap.", { "7 500 € d'amende", "3 mois de prison (6 min)" }, { "PVI" }),
                Infraction("LIB-015", AFD, "Injure publique", "Proférer publiquement une expression outrageante ou méprisante envers une personne.", { "2 750 € d'amende" }, { "PVI" }),
                Infraction("LIB-016", DL, "Menace de mort ou d'atteinte aux biens dangereuse pour les personnes à l'encontre d'un dépositaire de l'autorité publique", "Menacer un agent public de violences ou de mort en raison de ses fonctions.", { "18 000 € d'amende", "10 mois de prison (20 min)" }, { "PVI" }),
                Infraction("LIB-017", DL, "Menace de mort réitérée", "Menacer une personne de mort par parole, écrit, geste ou message.", { "12 000 € d'amende", "6 mois de prison (12 min)" }, { "PVI" }),
                Infraction("LIB-018", CT, "Menace réitérée de dégradation légère", "Menacer une personne de violences de manière verbale.", { "380 € d'amende" }),
                Infraction("LIB-019", CT, "Menace réitérée de destruction", "Menacer une personne de violences de manière verbale.", { "380 € d'amende" }),
                Infraction("LIB-020", CT, "Menace réitérée de violences", "Menacer une personne de violences de manière verbale.", { "900 € d'amende" }),
                Infraction("LIB-021", DL, "Proxénétisme", "Aider, protéger ou tirer profit de la prostitution d'autrui.", { "45 000 € d'amende", "1 ans et 11 mois de prison (46 min)", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("LIB-022", AFD, "Recours à la prostitution : sollicitation, acceptation ou obtention de relations de nature sexuelle contre rémunération ou promesse de rémunération", "Solliciter publiquement autrui en vue d'une relation tarifée.", { "2 750 € d'amende" }),
                Infraction("LIB-023", CR, "Traite des êtres humains", "Recruter, transporter ou héberger une personne afin de l'exploiter.", { "112 500 € d'amende", "4 ans de prison (1 h 36)", "Saisie des biens" }, MAJOR_ACTS)
            }
        },
        -- ====================================================================
        {
            id = "penal_biens",
            title = "Atteintes aux biens",
            icon = "fas fa-house-crack",
            description = "Vols, braquages, cambriolages, dégradations et incendies.",
            articles = {
                Infraction("BIE-001", CR, "Braquage de banque", "Dérober des fonds ou des valeurs dans une agence bancaire en utilisant une arme ou en menaçant de s’en servir.", { "75 000 € d'amende", "3 ans de prison (1 h 12)", "Saisie des armes", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("BIE-002", CR, "Braquage de bijouterie", "Dérober des bijoux, des fonds ou des valeurs dans une bijouterie en utilisant une arme ou en menaçant de s’en servir.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)", "Saisie des armes", "Restitution des biens" }, MAJOR_ACTS),
                Infraction("BIE-003", CR, "Braquage de la banque centrale", "Dérober des fonds ou des valeurs dans une banque centrale en utilisant une arme ou en menaçant de s’en servir.", { "120 000 € d'amende", "3 ans et 6 mois de prison (1 h 24)", "Saisie des armes", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("BIE-004", CR, "Braquage de supérette ou de station-service", "Dérober de l’argent ou des marchandises dans une supérette ou une station-service en utilisant une arme ou en menaçant de s’en servir.", { "37 500 € d'amende", "1 ans et 8 mois de prison (40 min)", "Saisie des armes", "Restitution des fonds" }, MAJOR_ACTS),
                Infraction("BIE-005", DL, "Dégradation ou détérioration du bien d’autrui par un moyen dangereux pour les personnes", "Abîmer volontairement le bien d’autrui par un incendie ou un autre moyen susceptible de mettre des personnes en danger.", { "18 000 € d'amende", "8 mois de prison (16 min)", "Remboursement des dégâts" }, { "PVI" }),
                Infraction("BIE-006", DL, "Dégradation ou détérioration d’un bien appartenant à autrui, avec un dommage qui dépasse le dommage léger", "Abîmer volontairement le bien d’une autre personne en causant un dommage qui dépasse le dommage léger.", { "9 000 € d'amende", "4 mois de prison (8 min)", "Remboursement des dégâts" }, { "PVI" }),
                Infraction("BIE-007", AFD, "Dégradation ou détérioration légère d’un bien par inscription, signe ou dessin", "Tracer des inscriptions ou causer un dommage léger sur un bien d'autrui.", { "2 250 € d'amende", "Remise en état" }),
                Infraction("BIE-008", DL, "Destruction du bien d’autrui par un moyen dangereux pour les personnes", "Détruire volontairement le bien d’autrui par un incendie ou un autre moyen susceptible de mettre des personnes en danger.", { "36 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Remboursement des dégâts" }, MAJOR_ACTS),
                Infraction("BIE-009", AFD, "Installation illicite sur le terrain d’autrui", "S'installer et se maintenir dans un bien d'autrui sans droit.", { "2 750 € d'amende", "Expulsion immédiate" }),
                Infraction("BIE-010", AFD, "Introduction dans un local à usage d'habitation, commercial, agricole ou professionnel à l'aide de manœuvres, menace, voies de fait ou contrainte - occupation frauduleuse", "Pénétrer sans autorisation sur un terrain ou dans un bâtiment privé non habité.", { "1 500 € d'amende" }),
                Infraction("BIE-011", DL, "Recel de bien provenant d’un vol", "Garder, cacher ou transmettre un bien en sachant qu’il a été volé.", { "15 000 € d'amende", "8 mois de prison (16 min)", "Confiscation des biens" }, { "PVI" }),
                Infraction("BIE-012", DL, "Vol ou tentatite de vol aggravé par deux circonstances", "Vol ou tentative de vol aggravée avec deux des circonstances suivantes : en réunion ; en bande organisé ; en usurpant d'une qualité publique ; avec violence ; dans une habitation ou un lieu d’entrepôt ; avec destruction, dégradation ou détérioration ; avec un visage volontairement dissimulé", { "45 000 € d'amende", "2 ans et 2 mois de prison (52 min)", "Restitution du/des bien(s)", "Saisie des armes", "Saisie du matériel" }, MAJOR_ACTS),
                Infraction("BIE-013", DL, "Vol ou tentatite de vol aggravé par trois circonstances", "Vol ou tentative de vol aggravée avec trois des circonstances suivantes : en réunion ; en bande organisé ; en usurpant d'une qualité publique ; avec violence ; dans une habitation ou un lieu d’entrepôt ; avec destruction, dégradation ou détérioration ; avec un visage volontairement dissimulé", { "67 500 € d'amende", "2 ans et 2 mois de prison (52 min)", "Restitution du/des bien(s)", "Saisie des armes", "Saisie du matériel" }, MAJOR_ACTS),
                Infraction("BIE-014", CR, "Vol ou tentative de vol avec arme", "Commettre ou tenter un vol en utilisant une arme, en menaçant de s’en servir, ou en portant une arme soumise à autorisation ou dont le port est interdit.", { "30 000 € d'amende", "1 ans et 1 mois de prison (26 min)", "Restitution du/des bien(s)", "Saisie de/des arme(s)" }, MAJOR_ACTS),
                Infraction("BIE-015", DL, "Vol ou tentative de vol avec violence", "Commettre ou tenter un vol en exerçant des violences sur une personne avant, pendant ou après les faits.", { "15 000 € d'amende", "10 mois de prison (20 min)", "Restitution du/des bien(s)" }, { "PVI" }),
                Infraction("BIE-016", DL, "Vol ou tentative de vol en réunion", "Commettre ou tenter un vol à plusieurs, comme auteurs ou complices, sans former une bande organisée.", { "15 000 € d'amende", "10 mois de prison (20 min)", "Restitution du/des bien(s)" }, { "PVI" }),
                Infraction("BIE-017", DL, "Vol ou tentative de vol par effraction dans un local d’habitation ou un lieu d’entrepôt.", "Entrer par effraction dans une habitation ou un entrepôt et y dérober ou tenter d’y dérober des biens.", { "15 000 € d'amende", "1 ans et 1 mois de prison (26 min)", "Restitution des biens", "Saisie du matériel" }, MAJOR_ACTS),
                Infraction("BIE-018", AFD, "Vol ou tentative de vol simple", "Dérober un bien appartenant à autrui ou commencer à le dérober sans y parvenir.", { "3 750 € d'amende", "Restitution du/des bien(s)" })
            }
        },
        -- ====================================================================
        {
            id = "penal_finance",
            title = "Escroqueries et délinquance financière",
            icon = "fas fa-sack-dollar",
            description = "Fraudes, extorsion, faux, fausse monnaie, blanchiment et jeux illégaux.",
            articles = {
                Infraction("FIN-001", DL, "Abus de biens sociaux", "Utiliser les fonds d'une entreprise à des fins personnelles contraires à son intérêt.", { "30 000 € d'amende", "1 ans et 1 mois de prison (26 min)", "Interdiction de gérer" }, { "PVI" }),
                Infraction("FIN-002", DL, "Abus de confiance", "Détourner, au préjudice d’autrui, de l’argent ou un bien qu’on s’était engagé à rendre ou à utiliser d’une manière précise.", { "15 000 € d'amende", "8 mois de prison (16 min)", "Remboursement du préjudice" }, { "PVI" }),
                Infraction("FIN-003", DL, "Accès frauduleux dans un système de traitement automatisé de données", "Accéder frauduleusement au système informatique d’un distributeur automatique de billets.", { "30 000 € d'amende", "1 ans et 3 mois de prison (30 min)", "Saisie du matériel" }, { "PVI" }),
                Infraction("FIN-004", DL, "Banqueroute frauduleuse", "Organiser l'insolvabilité d'une entreprise ou détourner ses actifs.", { "37 500 € d'amende", "1 ans et 4 mois de prison (32 min)", "Interdiction de gérer" }, MAJOR_ACTS),
                Infraction("FIN-005", DL, "Blanchiment : concours à une opération de placement, dissimulation ou conversion du produit d'un crime ou d'un délit", "Participer à une opération qui consiste à placer, cacher ou convertir de l’argent provenant d’un crime ou d’un délit.", { "45 000 € d'amende", "1 ans et 8 mois de prison (40 min)", "Saisie des fonds et biens" }, MAJOR_ACTS),
                Infraction("FIN-006", DL, "Blanchiment aggravé : concours en bande organisée à une opération de placement, dissimulation ou conversion du produit d'un crime ou d'un délit", "Participer à une opération préparée en groupe pour placer, cacher ou convertir de l’argent issu d’un crime ou d’un délit.", { "90 000 € d'amende", "3 ans de prison (1 h 12)", "Saisie des fonds et biens", "Fermeture des entreprises" }, MAJOR_ACTS),
                Infraction("FIN-007", CR, "Contrefaçon ou falsification de monnaie ayant cours légal", "Fabriquer de faux billets ou de fausses pièces, ou falsifier de la monnaie authentique ayant cours légal.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)", "Saisie du matériel" }, MAJOR_ACTS),
                Infraction("FIN-008", DL, "Escroquerie", "Tromper une personne en utilisant un faux nom, en se faisant passer pour quelqu’un d’autre ou en recourant à une mise en scène, pour l’amener à remettre de l’argent, un bien ou à fournir un service.", { "18 000 € d'amende", "10 mois de prison (20 min)", "Remboursement du préjudice" }, MAJOR_ACTS),
                Infraction("FIN-009", DL, "Escroquerie réalisée en bande organisée", "Préparer l’escroquerie en groupe et tromper une personne pour l’amener à remettre de l’argent, un bien ou à fournir un service.", { "45 000 € d'amende", "1 ans et 8 mois de prison (40 min)", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("FIN-010", DL, "Extorsion", "Forcer une personne, par la violence, la menace de violences ou la contrainte, à remettre de l’argent ou un bien, à signer un document, à prendre un engagement ou à révéler un secret.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Restitution des fonds" }, MAJOR_ACTS),
                Infraction("FIN-011", DL, "Faux et usage de faux", "Créer, modifier ou utiliser un document falsifié (contrat, facture, attestation...).", { "18 000 € d'amende", "10 mois de prison (20 min)", "Saisie des documents" }, MAJOR_ACTS),
                Infraction("FIN-012", DL, "Fraude fiscale par dissimulation de sommes", "Cacher volontairement des revenus ou d’autres sommes imposables pour réduire l’impôt dû.", { "37 500 € d'amende", "1 ans et 1 mois de prison (26 min)", "Régularisation des sommes" }, MAJOR_ACTS),
                Infraction("FIN-013", DL, "Mise en circulation de monnaie ayant cours légal contrefaisante ou falsifiee", "Utiliser un billet ou une pièce comme moyen de paiement en sachant qu’il s’agit de fausse monnaie.", { "12 000 € d'amende", "6 mois de prison (12 min)", "Saisie des billets" }, MAJOR_ACTS),
                Infraction("FIN-014", DL, "Octroi d’un prêt usuraire", "Accorder un prêt dont le taux effectif global dépasse le plafond légal applicable à ce type de prêt au moment où il est accordé.", { "22 500 € d'amende", "10 mois de prison (20 min)", "Annulation de la dette" }, { "PVI" }),
                Infraction("FIN-015", DL, "Production industrielle de marchandise présentée sous une marque contrefaisante", "Fabriquer à l’échelle industrielle des produits portant une marque contrefaite.", { "36 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Confiscation du stock" }, MAJOR_ACTS),
                Infraction("FIN-016", DL, "Réalisation d'opération de jeux d'argent et de hasard prohibés", "Organiser un jeu d’argent interdit et y faire participer des joueurs.", { "30 000 € d'amende", "1 ans et 1 mois de prison (26 min)", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("FIN-017", DL, "Recel de bien provenant d'un crime ou d'un délit", "Garder de l’argent en sachant qu’il provient d’un crime ou d’un délit commis par quelqu’un d’autre.", { "Saisie intégrale des fonds", "7 500 € d'amende", "3 mois de prison (6 min)" }, MAJOR_ACTS),
                Infraction("FIN-018", DL, "Usurpation d'identité", "Utiliser l'identité ou les papiers d'une autre personne.", { "15 000 € d'amende", "8 mois de prison (16 min)" }, { "PVI" }),
                Infraction("FIN-019", DL, "Vente ou mise en vente de marchandises sous une marque contrefaite", "Vendre ou proposer à la vente des produits portant une marque contrefaite.", { "18 000 € d'amende", "8 mois de prison (16 min)", "Confiscation du stock" }, { "PVI" })
            }
        },
        -- ====================================================================
        {
            id = "penal_autorite",
            title = "Autorité publique et justice",
            icon = "fas fa-building-shield",
            description = "Infractions contre les forces de l'ordre, les institutions et l'action de la police.",
            articles = {
                Infraction("AUT-001", DL, "Appels téléphoniques malveillants réitérés", "Appeler à plusieurs reprises un service d’urgence dans le but de perturber son fonctionnement.", { "5 750 € d'amende" }, { "PVI" }),
                Infraction("AUT-002", DL, "Corruption active : proposition ou fourniture d'avantage à une personne dépositaire de l'autorité publique", "Proposer, promettre ou donner de l’argent, un cadeau ou un autre avantage à un agent public ou à un élu pour qu’il accomplisse ou s’abstienne d’accomplir un acte lié à ses fonctions, ou pour l’en récompenser.", { "30 000 € d'amende", "1 ans et 1 mois de prison (26 min)", "Saisie des sommes proposées" }, MAJOR_ACTS),
                Infraction("AUT-003", DL, "Corruption passive : sollicitation ou acceptation d'avantage par une personne dépositaire de l'autorité publique", "Demander ou accepter de l’argent, un cadeau ou un autre avantage en échange d’un acte ou d’une abstention liés à ses fonctions, ou en récompense de ceux-ci.", { "60 000 € d'amende", "2 ans de prison (48 min)", "Radiation des forces de l'ordre" }, MAJOR_ACTS),
                Infraction("AUT-004", DL, "Dénonciation calomnieuse", "Accuser une personne précise auprès de la police, d’une autorité compétente ou de son employeur, en sachant que les faits signalés sont faux en tout ou en partie et qu’ils peuvent entraîner une sanction.", { "15 000 € d'amende", "8 mois de prison (16 min)" }, MAJOR_ACTS),
                Infraction("AUT-005", DL, "Dénonciation mensongère à une autorité judiciaire ou administrative entraînant des recherches inutiles", "Signaler volontairement un crime, un incendie ou un danger inexistant aux services d'urgence.", { "10 500 € d'amende", "5 mois de prison (10 min)", "Remboursement des moyens engagés" }, { "PVI" }),
                Infraction("AUT-006", DL, "Destruction de document ou objet concernant un crime ou un délit pour faire obstacle à la manifestation de la vérité", "Détruire volontairement un document ou un objet lié à un crime ou à un délit pour empêcher que la vérité soit établie.", { "18 000 € d'amende", "11 mois de prison (22 min)" }, MAJOR_ACTS),
                Infraction("AUT-007", DL, "Embuscade dans le but de commettre des violences avec usage ou menace d'une arme", "Attendre un policier ou un gendarme dans un lieu déterminé pour commettre des violences contre lui avec une arme ou sous la menace d’une arme, à l’occasion de ses fonctions ou en raison de sa qualité.", { "60 000 € d'amende", "2 ans et 2 mois de prison (52 min)" }, MAJOR_ACTS),
                Infraction("AUT-008", DL, "Embuscade en réunion dans le but de commettre des violences avec usage ou menace d'une arme", "Agir à plusieurs pour attendre un policier ou un gendarme dans un lieu déterminé afin de commettre des violences contre lui avec une arme ou sous la menace d’une arme, à l’occasion de ses fonctions ou en raison de sa qualité.", { "90 000 € d'amende", "3 ans et 6 mois de prison (1 h 24)" }, MAJOR_ACTS),
                Infraction("AUT-009", DL, "Évasion", "S’échapper et se soustraire à la garde à laquelle on est soumis en tant que détenu.", { "30 000 € d'amende", "1 ans et 11 mois de prison supplémentaires (46 min)" }, MAJOR_ACTS),
                Infraction("AUT-010", DL, "Faux témoignage sous serment devant une juridiction ou un officier de police judiciaire", "Mentir volontairement en témoignant sous serment devant un tribunal ou devant un officier de police judiciaire.", { "15 000 € d'amende", "6 mois de prison (12 min)" }, { "PVI" }),
                Infraction("AUT-011", DL, "Fourniture de moyen à un détenu pour une évasion", "Fournir volontairement à un détenu un moyen d’échapper à la garde à laquelle il est soumis.", { "45 000 € d'amende", "2 ans de prison (48 min)" }, MAJOR_ACTS),
                Infraction("AUT-012", DL, "Fourniture de moyen à un détenu pour une évasion avec usage d'arme ou substance incendiaire", "Attaquer un convoi pénitentiaire pour permettre à un détenu de s’évader pendant son transfert.", { "90 000 € d'amende", "3 ans et 6 mois de prison (1 h 24)" }, MAJOR_ACTS),
                Infraction("AUT-013", DL, "Immixtion dans une fonction publique", "Accomplir sans y être habilité un acte réservé au titulaire d’une fonction publique, par exemple effectuer un contrôle d’identité en se faisant passer pour un policier.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)" }, { "PVI" }),
                Infraction("AUT-014", AFD, "Outrage à un pompier", "Tenir des propos ou faire des gestes qui portent atteinte à la dignité d’un pompier ou au respect dû à sa fonction, pendant ou à l’occasion de ses missions.", { "3 750 € d'amende" }),
                Infraction("AUT-015", AFD, "Outrage à une personne chargée d'une mission de service public", "Tenir des propos ou faire des gestes qui portent atteinte à la dignité d’une personne ou au respect dû à sa fonction, pendant ou à l’occasion de sa mission de service public.", { "1 750 € d'amende" }),
                Infraction("AUT-016", AFD, "Outrage à une personne dépositaire de l’autorité publique", "Adresser à un maire, à un préfet ou à une autre personne dépositaire de l’autorité publique des paroles ou des gestes offensants à l’occasion de ses fonctions.", { "3 750 € d'amende" }),
                Infraction("AUT-017", DL, "Port illégal de costume, d'uniforme ou de décoration", "Porter en public, sans en avoir le droit, un uniforme ou une décoration réglementés par l’autorité publique, comme un uniforme officiel de police.", { "12 000 € d'amende", "6 mois de prison (12 min)", "Confiscation de la tenue" }, { "PVI" }),
                Infraction("AUT-018", DL, "Prise du nom d'un tiers pouvant déterminer des poursuites pénales contre lui", "Donner le nom d’une autre personne lors d’un contrôle, dans des circonstances pouvant entraîner des poursuites pénales contre elle.", { "9 000 € d'amende", "5 mois de prison (10 min)" }, { "PVI" }),
                Infraction("AUT-019", DL, "Rébellion", "Opposer une résistance violente à un agent public qui intervient dans le cadre de ses fonctions, par exemple lors d’une interpellation.", { "12 000 € d'amende", "8 mois de prison (16 min)" }, { "PVI" }),
                Infraction("AUT-020", DL, "Rébellion avec arme", "Opposer une résistance violente à un agent public qui intervient dans le cadre de ses fonctions, alors qu’on est armé.", { "24 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("AUT-021", DL, "Rébellion avec arme commise en réunion", "Opposer à plusieurs une résistance violente à un agent qui intervient dans le cadre de ses fonctions, alors qu’au moins l’un des participants est armé.", { "32 000 € d'amende", "2 ans de prison (48 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("AUT-022", DL, "Refus, par le conducteur d’un véhicule, d’obtempérer à une sommation de s’arrêter", "Ne pas s’arrêter au volant malgré l’ordre donné par un policier ou un autre agent habilité, identifiable à ses insignes.", { "11 250 € d'amende", "8 mois de prison (16 min)", "Mise en fourrière" }, { "PVI" }),
                Infraction("AUT-023", DL, "Refus, par le conducteur d'un véhicule, d'obtempérer à une sommation de s'arrêter exposant directement autrui à un risque de mort ou d'infirmité permanente", "Refuser de s’arrêter à l’ordre d’un agent habilité et, par sa conduite, exposer directement une autre personne à un risque de mort ou de handicap permanent.", { "22 500 € d'amende", "1 ans et 3 mois de prison (30 min)", "Saisie du véhicule", "Retrait du permis" }, { "PVI" }),
                Infraction("AUT-024", DL, "Soustraction d'un criminel à l'arrestation ou aux recherches", "Héberger ou aider l’auteur ou le complice d’un crime pour lui permettre d’échapper aux recherches ou à son arrestation.", { "12 000 € d'amende", "6 mois de prison (12 min)" }, { "PVI" }),
                Infraction("AUT-025", DL, "Subornation de témoin", "Menacer un témoin ou faire pression sur lui pour qu’il mente dans sa déposition ou qu’il s’abstienne de témoigner.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)" }, { "PVI" }),
                Infraction("AUT-026", DL, "Tentative d'évasion", "Commencer à s’échapper alors qu’on est détenu, puis échouer ou être arrêté avant d’y parvenir pour une raison indépendante de sa volonté.", { "15 000 € d'amende", "1 ans et 1 mois de prison supplémentaires (26 min)" }, MAJOR_ACTS),
                Infraction("AUT-027", DL, "Trafic d'influence actif", "Proposer un avantage à un agent public ou à un élu pour qu’il use abusivement de son influence auprès d’une autorité publique afin d’obtenir une décision favorable.", { "30 000 € d'amende", "1 ans et 1 mois de prison (26 min)" }, MAJOR_ACTS),
                Infraction("AUT-028", DL, "Usage de faux document administratif", "Présenter lors d’un contrôle de police une carte d’identité en sachant qu’elle est fausse ou falsifiée.", { "15 000 € d'amende", "6 mois de prison (12 min)" }, { "PVI" }),
                Infraction("AUT-029", DL, "Violation par une personne physique d'une interdiction prononcée pour le contrôle judiciaire", "Enfreindre une interdiction imposée par le juge à une société ou à une autre personne morale placée sous contrôle judiciaire.", { "12 000 € d'amende", "8 mois de prison (16 min)" }, { "PVI" }),
                Infraction("AUT-030", AFD, "Refus de décliner ou de justifier son identité lors d'un contrôle", "Refuser volontairement de donner son nom ou de présenter une pièce d’identité à un agent habilité, lors d’un contrôle régulier (CI-001) ou en garde à vue. L’oubli de ses papiers n’est pas un refus si la personne donne son identité.", { "1 750 € d'amende", "Vérification d'identité au poste" })
            }
        },
        -- ====================================================================
        {
            id = "penal_ordre",
            title = "Ordre et tranquillité publics",
            icon = "fas fa-people-group",
            description = "Comportements sur la voie publique, rassemblements, nuisances et émeutes.",
            articles = {
                Infraction("ORD-001", CT, "Bruit ou tapage nocturne troublant la tranquillité d’autrui", "Provoquer un bruit excessif troublant la tranquillité du voisinage.", { "380 € d'amende", "Saisie possible du matériel" }),
                Infraction("ORD-002", CT, "Consommation d'alcool interdite sur la voie publique", "Consommer de l'alcool dans une zone où cela est interdit.", { "1 135 € d'amende", "Confiscation de l'alcool" }),
                Infraction("ORD-003", CT, "Dissimulation volontaire du visage, sans motif légitime, afin de ne pas être identifié lors de manifestation sur la voie publique faisant craindre des atteintes à l'ordre public", "Dissimuler volontairement son visage pour ne pas être identifié pendant une infraction.", { "3 000 € d'amende" }),
                Infraction("ORD-004", CT, "Divagation d'animal dangereux", "Laisser circuler sans contrôle un animal susceptible d'être dangereux.", { "1 135 € d'amende", "Remise possible de l’animal à un organisme de protection animale" }),
                Infraction("ORD-005", AFD, "Entrave à la circulation des véhicules sur une voie publique", "Bloquer volontairement une rue avec des obstacles, véhicules ou en mettant le feu à des objets.", { "2 135 € d'amende" }),
                Infraction("ORD-006", CT, "Ivresse publique manifeste", "Se trouver en état d'ivresse évident dans un lieu public.", { "1150 € d'amende", "Dégrisement en cellule possible" }),
                Infraction("ORD-007", CT, "Jet ou déversement sur une voie publique de substance incommodante ou nuisible à la salubrité ou à la sécurité publique", "Jeter, répandre ou laisser s’écouler sur la voie publique une substance susceptible de gêner le public ou de nuire à la salubrité ou à la sécurité publiques.", { "1 500 € d'amende" }),
                Infraction("ORD-008", CT, "Mendicité agressive", "Solliciter de l'argent de façon insistante, intimidante ou en groupe.", { "750 € d'amende" }),
                Infraction("ORD-009", AFD, "Occupation d'un espace commun d'immeuble collectif d'habitation en empêchant délibérément l'accès ou la circulation des personnes.", "Occuper à plusieurs un espace commun d’un immeuble d’habitation, comme un hall ou un couloir, en empêchant volontairement les personnes d’y accéder ou d’y circuler.", { "1 750 € d'amende" }),
                Infraction("ORD-010", AFD, "Organisation d'une manifestation sur la voie publique sans déclaration", "Organiser une fête, un concert ou un rassemblement important sans autorisation.", { "4 750 € d'amende", "Dispersion de l'événement" }),
                Infraction("ORD-011", DL, "Participation à un groupement forme en vue de la préparation de violences ou de destructions ou dégradations de biens", "Participer à un rassemblement au cours duquel des violences ou dégradations sont commises.", { "15 000 € d'amende", "10 mois de prison (20 min)" }, MAJOR_ACTS),
                Infraction("ORD-012", DL, "Participation avec arme à un attroupement après sommation de se disperser", "Continuer volontairement à participer à un attroupement, en étant porteur d’une arme, après deux sommations de se disperser.", { "15 750 € d'amende", "5 mois de prison (10 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ORD-013", AFD, "Participation sans arme à un attroupement après sommation de se disperser", "Continuer volontairement à participer à un attroupement, sans être porteur d’une arme, après deux sommations de se disperser.", { "3 750 € d'amende" }),
                Infraction("ORD-014", CT, "Port d’une tenue destinée à la dissimulation du visage dans un espace public", "Porter une cagoule ou un masque dissimulant entièrement le visage sans motif légitime.", { "1 500 € d'amende" }),
                Infraction("ORD-015", AFD, "Port ou transport sans motif légitime d’un artifice non détonant ou d’un article pyrotechnique", "Avoir sur soi ou transporter, sans raison légitime, un artifice non détonant ou un autre article pyrotechnique.", { "3 750 € d'amende", "Confiscation du matériel" }),
                Infraction("ORD-016", CT, "Uriner sur la voie publique", "Uriner ou déféquer dans un lieu public.", { "750 € d'amende" }),
                Infraction("ORD-017", AFD, "Vente à la sauvette", "Vendre des marchandises sur la voie publique sans autorisation.", { "1 750 € d'amende", "Confiscation de la marchandise" }),
                Infraction("ORD-018", AFD, "Vente à la sauvette avec voies de fait ou menaces", "Vendre des marchandises sur la voie publique sans autorisation.", { "2 750 € d'amende", "Confiscation de la marchandise" }),
                Infraction("ORD-019", CT, "Violation d'une interdiction ou manquement à une obligation édictée", "Franchir volontairement un cordon de police, un balisage, d'une zone d'intervention voir d'un couvre-feu.", { "1 750 € d'amende" })
            }
        },
        -- ====================================================================
        {
            id = "penal_armes",
            title = "Code des armes",
            icon = "fas fa-gun",
            description = "Port, détention, transport, usage, fabrication et commerce des armes.",
            articles = {
                Infraction("ARM-001", DL, "Cession d'arme, munition ou de leurs éléments de catégorie B à une personne non titulaire de l'autorisation de détention", "	Vendre ou remettre une arme, des munitions ou leurs éléments de catégorie B à une personne qui n’a pas l’autorisation de les détenir." .. CAT_B, { "12 500 € d'amende", "6 mois de prison (12 min)", "Retrait du permis d'arme", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-002", DL, "Cession de matériel de guerre, arme, munition ou de leurs éléments de catégorie A à une personne non titulaire de l'autorisation de détention", "Vendre ou remettre du matériel de guerre, une arme, des munitions ou leurs éléments de catégorie A à une personne qui n’a pas l’autorisation de les détenir." .. CAT_A, { "25 000 € d'amende", "1 ans de prison (24 min)", "Retrait du permis d'arme", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-003", DL, "Constitution ou reconstitution d'une arme", "Assembler des pièces pour constituer ou reconstituer une arme.", { "52 500 € d'amende", "2 ans de prison (48 min)", "Saisie du matériel" }, MAJOR_ACTS),
                Infraction("ARM-004", DL, "Détention non autorisée d'arme, munition ou de leurs éléments de catégorie B.", "Détenir sans l’autorisation requise une arme, des munitions ou leurs éléments de catégorie B." .. CAT_B, { "20 000 € d'amende", "8 mois de prison (16 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-005", DL, "Détention non autorisée de matériel de guerre, arme, munition ou de leurs éléments de catégorie A", "Détenir sans l’autorisation requise du matériel de guerre, une arme, des munitions ou leurs éléments de catégorie A." .. CAT_A, { "40 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-006", DL, "Détention sans déclaration d’une arme de catégorie C", "Détenir une arme de catégorie C sans avoir fait la déclaration obligatoire." .. CAT_C, { "12 000 € d'amende", "6 mois de prison (12 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-007", DL, "Fabrication ou commerce sans autorisation de matériels de guerre, armes, munitions et de leurs éléments de catégorie A ou B", "Fabriquer ou faire le commerce d’armes, de munitions, de leurs éléments ou de matériels de guerre de catégorie A ou B sans l’autorisation requise. Il faut une fabrication ou une vente : avoir une arme sur soi ne suffit pas.", { "60 000 € d'amende", "1 ans et 6 mois de prison (36 min)", "Saisie des armes et fonds" }, MAJOR_ACTS),
                Infraction("ARM-008", DL, "Modification d'une arme entraînant un changement de sa catégorie", "Modifier une arme de façon à la faire passer dans une autre catégorie.", { "18 000 € d'amende", "10 mois de prison (20 min)", "Saisie de l'arme" }, MAJOR_ACTS),
                Infraction("ARM-009", DL, "Obtention frauduleuse de document administratif constatant un droit, une identité ou une qualité, ou accordant une autorisation", "Obtenir un document administratif en donnant volontairement de fausses informations ou en utilisant un autre moyen frauduleux.", { "12 000 € d'amende", "5 mois de prison (10 min)" }, MAJOR_ACTS),
                Infraction("ARM-010", DL, "Port prohibé d'arme, munition ou de leurs éléments de catégorie B", "Porter sur soi ou garder à portée immédiate une arme, des munitions ou leurs éléments de catégorie B en violation des règles de port." .. CAT_B, { "40 000 € d'amende", "1 ans et 3 mois de prison (30 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-011", DL, "Port prohibé de matériel de guerre, arme, munition ou de leurs éléments de catégorie A", "Porter sur soi ou garder à portée immédiate du matériel de guerre, une arme, des munitions ou leurs éléments de catégorie A en violation des règles de port." .. CAT_A, { "60 000 € d'amende", "1 ans et 8 mois de prison (40 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-012", AFD, "Port sans motif légitime d’arme de catégorie D", "Porter sur soi ou garder à portée immédiate une arme de catégorie D sans raison légitime." .. CAT_D, { "2 750 € d'amende", "Saisie du/des arme(s)" }),
                Infraction("ARM-013", DL, "Port sans motif légitime d’une arme de catégorie C", "Porter sur soi ou garder à portée immédiate une arme de catégorie C sans raison légitime." .. CAT_C, { "22 500 € d'amende", "8 mois de prison (16 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-014", DL, "Transport sans motif légitime de matériel de guerre, arme, munition ou de leurs éléments de catégorie A", "Déplacer du matériel de guerre, une arme, des munitions ou leurs éléments de catégorie A sans raison légitime." .. CAT_A, { "20 000 € d'amende", "1 ans de prison (24 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-015", DL, "Transport sans motif légitime d’une arme blanche ou incapacitante de catégorie D", "Déplacer une arme blanche ou incapacitante de catégorie D sans raison légitime." .. CAT_D, { "5 000 € d'amende", "Saisie du/des arme(s)" }, { "PVI" }),
                Infraction("ARM-016", DL, "Transport sans motif légitime d’une arme, de munitions ou de leurs éléments de catégorie B", "Déplacer une arme, des munitions ou leurs éléments de catégorie B sans raison légitime." .. CAT_B, { "10 500 € d'amende", "6 mois de prison (12 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-017", DL, "Transport sans motif légitime d’une arme, de munitions ou de leurs éléments de catégorie C", "Déplacer une arme, des munitions ou leurs éléments de catégorie C sans raison légitime." .. CAT_C, { "10 500 € d'amende", "6 mois de prison (12 min)", "Saisie du/des arme(s)" }, MAJOR_ACTS),
                Infraction("ARM-018", DL, "Vente en bande organisée d'arme à feu dépourvue de marquage lisible permettant son identification", "Vendre, au sein d’un groupe qui a préparé l’infraction, une arme à feu dont le marquage d’identification est absent ou illisible.", { "80 000 € d'amende", "2 ans et 6 mois de prison (1 h)", "Saisie du/des arme(s) et fonds" }, MAJOR_ACTS)
            }
        },
        -- ====================================================================
        {
            id = "penal_stupefiants",
            title = "Stupéfiants",
            icon = "fas fa-cannabis",
            description = "Usage, détention, culture, production, transport et trafic de stupéfiants.",
            articles = {
                Infraction("STU-001", DL, "Blanchiment : concours à une opération de placement, dissimulation ou conversion du produit d'un délit de trafic de stupéfiants", "Aider à placer, dissimuler ou convertir l’argent ou les biens issus du trafic de stupéfiants.", { "52 500 € d'amende", "1 ans et 11 mois de prison (46 min)", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("STU-002", AFD, "Détention de stupéfiant inférieur ou égal à 20 unités", "Détenir sans autorisation de 1 à 20 unités de stupéfiants. 1 unité = 1 gramme, 1 pochon, 1 dose ou 1 cachet (exemple : 19 g).", { "3 750 € d'amende", "Confiscation des produits" }),
                Infraction("STU-003", DL, "Détention non autorisée de stupéfiants supérieur à 20 unités", "Détenir sans autorisation plus de 20 unités de stupéfiants. 1 unité = 1 gramme, 1 pochon, 1 dose ou 1 cachet ; 1 kg = 1 000 unités (exemples : 21 g, 21 kg).", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)", "Confiscation des produits" }, MAJOR_ACTS),
                Infraction("STU-004", CR, "Direction de groupement ayant pour objet une activité illicite liée aux stupéfiants", "Diriger un groupe qui mène une activité illicite liée aux stupéfiants.", { "120 000 € d'amende", "4 ans de prison (1 h 36)", "Saisie des biens" }, MAJOR_ACTS),
                Infraction("STU-005", DL, "Exercice illégal de la profession de pharmacien", "Effectuer sans habilitation une vente de médicaments réservée aux pharmaciens.", { "12 000 € d'amende", "6 mois de prison (12 min)", "Confiscation des produits" }, MAJOR_ACTS),
                Infraction("STU-006", CR, "Importation ou exportation non autorisé de stupéfiants", "Faire entrer des stupéfiants sur le térritoire ou les en faire sortir sans autorisation.", { "90 000 € d'amende", "3 ans et 6 mois de prison (1 h 24)", "Saisie du véhicule", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("STU-007", DL, "Offre ou cession non autorisée de stupéfiants", "Proposer, vendre ou donner des stupéfiants sans autorisation.", { "25 000 € d'amende", "1 ans de prison (24 min)", "Saisie des fonds" }, MAJOR_ACTS),
                Infraction("STU-008", CR, "Organisation de groupement ayant pour objet une activité illicite liée aux stupéfiants", "Mettre en place ou structurer un groupe voué à une activité illicite liée aux stupéfiants.", { "75 000 € d'amende", "3 ans de prison (1 h 12)", "Saisie des fonds et véhicules" }, MAJOR_ACTS),
                Infraction("STU-009", CR, "Production ou fabrication non autorisée de stupéfiants", "Produire ou fabriquer des stupéfiants sans autorisation.", { "33 750 € d'amende", "1 ans et 3 mois de prison (30 min)", "Destruction des plants", "Saisie du matériel", "Saisie du bien immobilier" }, MAJOR_ACTS),
                Infraction("STU-010", CR, "Production ou fabrication non autorisée de stupéfiants, en bande organisée", "Produire ou fabriquer illicitement des stupéfiants au sein d’un groupe organisé en vue de cette activité.", { "67 500 € d'amende", "2 ans et 6 mois de prison (1 h)", "Saisie du matériel", "Saisie du bien immobilier" }, MAJOR_ACTS),
                Infraction("STU-011", AFD, "Provocation à l'usage illicite ou au trafic de stupéfiants", "Inciter autrui à consommer illicitement des stupéfiants ou à participer à leur trafic.", { "3 750 € d'amende" }),
                Infraction("STU-012", DL, "Transport non autorisé de stupéfiants", "Déplacer consciemment des stupéfiants d’un lieu à un autre sans autorisation.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)", "Saisie du véhicule" }, MAJOR_ACTS),
                Infraction("STU-013", AFD, "Usage de stupéfiants", "Consommer illicitement un produit classé comme stupéfiant.", { "1 750 € d'amende", "Confiscation des produits" })
            }
        },
        -- ====================================================================
        {
            id = "penal_organise",
            title = "Crime organisé et terrorisme",
            icon = "fas fa-user-secret",
            description = "Organisations criminelles, gangs, explosifs, terrorisme et atteintes aux services essentiels.",
            articles = {
                Infraction("ORG-001", DL, "Apologie publique d'un acte de terrorisme", "Présenter publiquement un acte de terrorisme comme positif, justifié ou digne d’être approuvé.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)" }, MAJOR_ACTS),
                Infraction("ORG-002", DL, "Association de malfaiteurs", "Participer à un groupe ou à une entente qui prépare, par des actes concrets, un crime ou un délit majeur.", { "62 500 € d'amende", "1 ans et 4 mois de prison (32 min)" }, MAJOR_ACTS),
                Infraction("ORG-003", DL, "Concours à l'organisation ou au fonctionnement d'une organisation criminelle", "Aider volontairement, de façon fréquente ou importante, à organiser ou à faire fonctionner un groupe criminel structuré.", { "125 000 € d'amende", "4 ans et 6 mois de prison (1 h 48)" }, MAJOR_ACTS),
                Infraction("ORG-004", DL, "Dégradation ou détérioration de bien destiné à l'utilité ou la décoration publique", "Endommager volontairement, sans le détruire, un bien destiné à l’utilité publique (préfecture, hôpital, commissariat, véhicule de police ou de pompiers...) ou à la décoration publique (statue, tour Eiffel...).", { "60 000 € d'amende", "2 ans de prison (48 min)" }, MAJOR_ACTS),
                Infraction("ORG-005", CR, "Destruction de bien de nature à porter atteinte aux intérêts fondamentaux de la nation", "Détruire volontairement une installation ou un équipement essentiel (centrale électrique, serveurs de données...) d’une manière susceptible de porter atteinte aux intérêts fondamentaux de la nation.", { "120 000 € d'amende", "4 ans et 2 mois de prison (1 h 40)", "Remboursement des dégâts" }, MAJOR_ACTS),
                Infraction("ORG-006", DL, "Destruction de bien destiné à l'utilité ou la décoration publique", "Détruire volontairement un bien destiné à l’utilité publique (préfecture, hôpital, commissariat, véhicule de police ou de pompiers...) ou à la décoration publique (statue, tour Eiffel...).", { "120 000 € d'amende", "4 ans de prison (1 h 36)" }, MAJOR_ACTS),
                Infraction("ORG-007", DL, "Détention illégale de produit ou engin explosif", "Détenir un produit ou un engin explosif sans l’autorisation requise.", { "52 500 € d'amende", "2 ans de prison (48 min)", "Saisie du matériel" }, MAJOR_ACTS),
                Infraction("ORG-008", DL, "Détention non autorisée de dispositif destiné à rendre inoperant des équipements radioelectriques ou des appareils en intégrant", "Détenir sans autorisation un appareil conçu pour bloquer ou perturber le fonctionnement d’équipements radioélectriques.", { "15 000 € d'amende", "8 mois de prison (16 min)", "Saisie du matériel" }, { "PVI" }),
                Infraction("ORG-009", CR, "Détérioration de bien de nature à porter atteinte aux intérêts fondamentaux de la nation", "Endommager volontairement une installation ou un équipement essentiel d’une manière susceptible de porter atteinte aux intérêts fondamentaux de la nation.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)", "Remboursement des dégâts" }, MAJOR_ACTS),
                Infraction("ORG-010", DL, "Fabrication non autorisée d’un engin explosif ou incendiaire ou d’un produit explosif.", "Fabriquer un produit explosif ou un engin explosif ou incendiaire sans l’autorisation requise.", { "67 500 € d'amende", "2 ans et 6 mois de prison (1 h)", "Saisie du matériel" }, MAJOR_ACTS),
                Infraction("ORG-011", DL, "Menace réitérée de destruction dangereuse pour les personnes", "Menacer à plusieurs reprises de provoquer une explosion susceptible de mettre des personnes en danger.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)" }, { "PVI" }),
                Infraction("ORG-012", DL, "Participation à une association de malfaiteurs en vue de la préparation d'un acte de terrorisme", "Participer à un groupe ou à une entente qui prépare un acte de terrorisme, lorsque cette préparation est établie par des faits concrets.", { "112 500 € d'amende", "4 ans de prison (1 h 36)", "Saisie des biens" }, MAJOR_ACTS),
                Infraction("ORG-013", CR, "Participation à une association de malfaiteurs en vue de la préparation d'un crime aggravé par la commission en bande organisée", "Participer à un groupe qui prépare, par des actes concrets, un crime dont la peine est aggravée s’il est commis en bande organisée.", { "150 500 € d'amende", "4 ans et 6 mois de prison (1 H 48)" }, MAJOR_ACTS),
                Infraction("ORG-014", CR, "Terrorisme : assassinat", "Tuer volontairement une personne avec préméditation ou guet-apens dans le cadre d’une action visant à troubler gravement l’ordre public par l’intimidation ou la terreur.", { "150 000 € d'amende", "5 ans de prison (2 h)", "Saisie des biens" }, MAJOR_ACTS),
                Infraction("ORG-015", CR, "Terrorisme : meurtre", "Tuer volontairement une personne dans le cadre d’une action visant à troubler gravement l’ordre public par l’intimidation ou la terreur.", { "150 000 € d'amende", "5 ans de prison (2 h)", "Saisie des biens" })
            }
        },
        -- ====================================================================
        {
            id = "penal_route_circulation",
            title = "Code de la route — Circulation",
            icon = "fas fa-traffic-light",
            description = "Vitesse, signalisation, comportement au volant, alcool, stupéfiants et accidents.",
            articles = {
                Infraction("RTC-001", CT, "Arrêt ou stationnement dangereux", "S'arrêter ou ce stationner dans un virage, une intersection ou un lieu masquant la visibilité.", { "1 135 € d'amende", "3 points", "Mise en fourrière" }),
                Infraction("RTC-002", DL, "Blessures involontaires avec incapacité par conducteur de véhicule", "Blesser une personne sans le vouloir en conduisant, par imprudence ou négligence, et lui causer une incapacité.", { "9 000 € d'amende", "6 points", "4 mois de prison (8 min)" }),
                Infraction("RTC-003", CT, "Circulation d'un piéton sur une autoroute.", "Marcher voir traverser sur une autoroute.", { "380 € d'amende" }),
                Infraction("RTC-004", CT, "Circulation d'un véhicule en dehors de la chaussée, d'une voie verte ou  d'une aire piétonne.", "Rouler sur un trottoir, une pelouse, une voie piétonne ou une voie réservée.", { "1 135 € d'amende" }),
                Infraction("RTC-005", CT, "Circulation d'un véhicule en surcharge.", "Circuler avec un véhicule dont le chargement est dangereux/mal arimé voir que poid totale dépasse la limite fixé.", { "1135 € d'amende", "Imobilisation du véhicule jusqu'au déchargement" }),
                Infraction("RTC-006", CT, "Circulation d'un véhicule sur une route temporairement fermée.", " Passer voir forcer la signalisation indiquant la fermeture d'une route.", { "1 135 € d'amende", "3 points" }),
                Infraction("RTC-007", CT, "Circulation de véhicule de nuit ou par visibilité insuffisante, sans éclairage", "Circuler la nuit ou par mauvaise visibilité sans feux allumés.", { "1135 € d'amende", "4 points" }),
                Infraction("RTC-008", CT, "Circulation de véhicule en sens interdit.", "Circuler dans le sens interdit d'une voie.", { "1 135 € d'amende", "4 points" }),
                Infraction("RTC-009", CT, "Circulation sur une bande d'arrêt d'urgence", "Circuler sur la bande d'arrêt d'urgence.", { "1 135 € d'amende", "3 points" }),
                Infraction("RTC-010", CT, "Conduite d'un véhicule avec une concentration d'alcool par litre d'au moins 0,50 gramme dans le sang", "Conduire un véhicule avec un taux d’alcool dans le sang égal ou supérieur à 0,50 g/L et inférieur à 0,80 g/L.", { "1 135 € d'amende", "6 points" }),
                Infraction("RTC-041", DL, "Conduite de véhicule sous l'empire d'un état alcoolique d'au moins 0,80 gramme dans le sang", "Conduire un véhicule avec un taux d’alcool dans le sang égal ou supérieur à 0,80 g/L.", { "5 500 € d'amende", "Retrait du permis", "Mise en fourrière" }, { "PVI" }),
                Infraction("RTC-011", AFD, "Conduite d'un véhicule en répétant des manœuvres interdites (rodéo motorisé)", "Répéter volontairement des manœuvres interdites, par exemple en enchaînant les dérapages ou les roues arrière sur la voie publique.", { "2 750 € d'amende", "Mise en fourrière" }),
                Infraction("RTC-012", AFD, "Conduite d'un véhicule en répétant des manœuvres interdites en réunion (rodéo motorisé)", "Répéter volontairement des manœuvres interdites, par exemple en enchaînant les dérapages ou les roues arrière sur la voie publique en réunion.", { "3 750 € d'amende", "Mise en fourrière" }),
                Infraction("RTC-013", CT, "Conduite d'un véhicule sans laisser une distance de sécurité avec le précède.", "Ne pas respecter les distances minimales obligatoire.", { "1 135 € d'amende", "3 points" }),
                Infraction("RTC-014", CT, "Conduite d'une motocyclette sans port d'un casque homologué et attaché", "Conduite d'un deux-roues motorisé sans casque.", { "1135 € d'amende", "3 points" }),
                Infraction("RTC-016", CT, "Conduite imprudente caractérisée par une position ou manoeuvre acrobatique ou non conforme aux conditions normales d'utilisation d'un véhicule à moteur sur voie publique", "Réaliser un ou plusieurs wheeling.", { "680 € d'amende", "2 points" }),
                Infraction("RTC-017", DL, "Conduite d'un véhicule en ayant fait usage de substances ou plantes classées comme stupéfiants", "Conduire un véhicule après avoir consommé des stupéfiants, lorsque leur usage est confirmé par une analyse salivaire ou sanguine.", { "9 000 € d'amende", "5 mois de prison (10 min)", "Retrait du permis", "Mise en fourrière" }, { "PVI" }),
                Infraction("RTC-018", DL, "Délit de fuite", "Ne pas s’arrêter après avoir causé ou occasionné un accident, en sachant qu’il a eu lieu, pour tenter d’échapper à sa responsabilité.", { "12 000 € d'amende", "6 points", "6 mois de prison (12 min)" }, { "PVI" }),
                Infraction("RTC-020", CT, "Dépassement dangereux", "Dépasser par la droite, sur une ligne continue ou sans visibilité.", { "1 135 € d'amende", "3 points" }),
                Infraction("RTC-021", CT, "Excès de vitesse d'au moins 20 km/h et inférieur à 30 km/h.", "Dépasser la vitesse autorisée de 20 à 29 km/h.", { "1 135 € d'amende", "2 points" }),
                Infraction("RTC-022", CT, "Excès de vitesse d'au moins 30 km/h et inférieur à 40 km/h.", "Dépasser la vitesse autorisée de 30 à 39 km/h.", { "1 135 € d'amende", "3 points" }),
                Infraction("RTC-023", CT, "Excès de vitesse d'au moins 40 km/h et inférieur à 50 km/h.", "Dépasser la vitesse autorisée de 40 à 49 km/h.", { "1 135 € d'amende", "4 points" }),
                Infraction("RTC-024", CT, "Excès de vitesse d'au moins 5 km/h et inférieur à 20 km/h.", "Dépasser la vitesse autorisée de 5 km/h à 19 km/h.", { "1135 € d'amende", "1 point" }),
                Infraction("RTC-025", AFD, "Excès de vitesse d'au moins 50 km/h.", "Dépasser la vitesse autorisée de 50 km/h ou plus.", { "3 750 € d'amende", "Retrait du permis", "Mise en fourrière" }),
                Infraction("RTC-026", CT, "Inobservation, par conducteur de véhicule, d'une signalisation imposant une direction.", "Ne pas respecter une signalisation indiquant une direction.", { "350 € d'amende" }),
                Infraction("RTC-027", CT, "Inobservation, par conducteur de véhicule, de l'arrêt imposé par un feu rouge.", "Ne pas marquer l'arrêt à un feu rouge.", { "1 135 € d'amende", "4 points" }),
                Infraction("RTC-028", CT, "Inobservation, par conducteur, de l'arrêt imposé par le panneau « STOP ».", "Ne pas marquer l'arrêt à un stop.", { "1 1135 € d'amende", "4 points" }),
                Infraction("RTC-029", CT, "Non-port de casque homologué et attaché par passager d'une motocyclette", "Passager d'un deux-roues motorisé sans casque.", { "1135 € d'amende" }),
                Infraction("RTC-030", DL, "Refus, par le conducteur d'un véhicule, de se soumettre aux vérifications tendant à etablir l'état alcoolique", "Refuser, lors d’un contrôle routier, la vérification destinée à mesurer son taux d’alcool, par éthylomètre ou par prise de sang.", { "7 500 € d'amende", "6 points", "4 mois de prison (8 min)" }, { "PVI" }),
                Infraction("RTC-031", DL, "Refus, par le conducteur d’un véhicule, de se soumettre aux vérifications de l’usage de stupéfiants", "Refuser, lors d’un contrôle routier, le prélèvement salivaire ou sanguin destiné à vérifier si l’on a consommé des stupéfiants.", { "7 500 € d'amende", "6 points", "4 mois de prison (8 min)" }, { "PVI" }),
                Infraction("RTC-032", CT, "Refus de priorité à un véhicule d'intérêt général prioritaire usant des avertisseurs spéciaux.", "Ne pas laisser passer un véhicule de police, d'ambulance ou de pompiers en intervention.", { "1 135 € d'amende", "4 points" }),
                Infraction("RTC-033", CT, "Refus de priorité.", "Ne pas céder le passage à un véhicule ou un piéton prioritaire.", { "1 135 € d'amende", "4 points" }),
                Infraction("RTC-034", CT, "Stationnement gênant", "Stationner sur un trottoir, un passage piéton, une place réservée ou en double file.", { "350 € d'amende", "Mise en fourrière possible" }),
                Infraction("RTC-035", CT, "Stationnement très gênant", "Stationner devant une caserne, un hôpital, une sortie de secours ou une borne incendie.", { "1135 € d'amende", "Mise en fourrière" }),
                Infraction("RTC-036", CT, "Transport de passagers en nombre supérieur à celui des places assises mentionné certificat d'immatriculation du véhicule.", "Laisser une personne voyager sur le toit, le capot ou accrochée au véhicule.", { "1 500 € d'amende", "3 points" }),
                Infraction("RTC-037", CT, "Usage abusif, de jour, de l'avertisseur sonore d'un véhicule", "Klaxonner sans nécessité, de manière excessive.", { "350 € d'amende" }),
                Infraction("RTC-038", CT, "Usage du téléphone au volant", "Tenir un téléphone en main en conduisant.", { "1 135 € d'amende", "3 points" }),
                Infraction("RTC-039", CT, "Usage, de nuit, de l'avertisseur sonore d'un véhicule", "Faire usage du klaxon la nuit.", { "350 € d'amende" }),
                Infraction("RTC-040", CT, "Vitesse excessive eu égard aux circonstances", "Dépasser la vitesse autorisée, sans que la vitesse ne soit relevée.", { "1135 € d'amende" })
            }
        },
        -- ====================================================================
        {
            id = "penal_route_vehicules",
            title = "Code de la route — Permis et véhicules",
            icon = "fas fa-id-card",
            description = "Permis, assurance, immatriculation, documents et conformité des véhicules.",
            articles = {
                Infraction("RTV-017", CT, "Abandon d'une épave de véhicule", "Laisser un véhicule accidenté ou d'une épave sur la voie publique.", { "2 000 € d'amende", "Mise en fourrière" }),
                Infraction("RTV-005", AFD, "Circulation avec un véhicule terrestre à moteur sans assurance", "Circuler avec un véhicule non assuré.", { "1 750 € d'amende", "Mise en fourrière" }),
                Infraction("RTV-013", CT, "Circulation de véhicule à moteur pourvu d'un dispositif d'éclairage ou de signalisation non réglementaire", "Circuler avec des néons, des feux de couleur ou des phares non homologués.", { "680 € d'amende", "Remise en conformité" }),
                Infraction("RTV-008", CT, "Circulation d'un véhicule à moteur avec une plaque d'immatriculation non conforme.", "Modifier sa plaque d'immatriculation par un modèle non conforme.", { "1 135 € d'amende", "Remise en conformité" }),
                Infraction("RTV-007", CT, "Circulation d'un véhicule à moteur non muni de plaque d'immatriculation visible", "Circuler avec une plaque absente, masquée ou abîmée.", { "1135 € d'amende", "Mise en fourrière possible" }),
                Infraction("RTV-014", CT, "Circulation d'un véhicule ou élément de véhicule non réceptionné ou non conforme à un type réceptionné", "Circuler avec un véhicule modifié de façon dangereuse ou non conforme.", { "680 € d'amende", "Mise en fourrière" }),
                Infraction("RTV-002", AFD, "Conduite d'un véhicule à moteur malgré l'annulation judiciaire du permis de conduire. ", "Conduire alors que son permis est suspendu, retiré ou annulé.", { "3 750 € d'amende", "Saisie du véhicule" }),
                Infraction("RTV-003", AFD, "Conduite d'un véhicule avec un permis de conduire d'une catégorie n'autorisant pas sa conduite.", "Conduire un poids lourd, une moto ou un bus sans la catégorie de permis requise.", { "2 135 € d'amende", "Immobilisation du véhicule" }),
                Infraction("RTC-019", CT, "Conduite d'un véhicule ne respectant pas les précriptions réglementaires de transparence des vitres.", " Teinté ces vitres au dessus du pourcentage légal.", { "1 135 € d'amende", "3 points", "Remise en conformité" }),
                Infraction("RTV-001", AFD, "Conduite d'un véhicule sans permis", "Conduire un véhicule sans jamais avoir obtenu le permis correspondant.", { "2 750 € d'amende", "Mise en fourrière" }),
                Infraction("RTV-011", CT, "Émission de bruits gênants par véhicule à moteur", "Circuler avec un pot d'échappement modifié ou un véhicule excessivement bruyant.", { "1 135 € d'amende", "Remise en conformité" }),
                Infraction("RTV-009", DL, "Fausse plaque d'immatriculation", "Circuler avec une plaque falsifiée, doublée ou appartenant à un autre véhicule.", { "12 000 € d'amende", "6 points", "6 mois de prison (12 min)", "Saisie du véhicule" }, { "PVI" }),
                Infraction("RTC-015", CT, "Maintien en circulation d'un véhicule gravement accidenté", "Circuler avec un véhicule endommagé, plus portes, plus de pare-choc...", { "1 135 € d'amende", "Imobilisation jusqu'à la réparation" }),
                Infraction("RTV-018", DL, "Maquillage de véhicule", "Modifier le numéro de châssis, la couleur ou les plaques d'un véhicule volé pour le revendre.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)", "Saisie du véhicule" }, { "PVI" }),
                Infraction("RTV-006", CT, "Non-présentation immédiate du certificat d'immatriculation.", "Circuler sans certificat d'immatriculation ou avec un certificat non conforme.", { "330 € d'amende", "Immobilisation du véhicule possible" }),
                Infraction("RTV-004", CT, "Non-présentation immédiate par le conducteur d'un véhicule du permis de conduire.", "Ne pas être en mesure de présenter son permis lors d'un contrôle.", { "330 € d'amende" }),
                Infraction("RTV-016", DL, "Refus de se soumettre aux vérifications", "Refuser l'inspection du véhicule ou les vérifications légalement demandées.", { "4 500 € d'amende", "3 points", "2 mois de prison (4 min)" }, { "PVI" }),
                Infraction("RTV-012", CT, "Usage, par conducteur de véhicule, de trompe à sons multiples, de sirene ou de sifflet", "Actionner, en tant que conducteur, un klaxon à plusieurs sons, une sirène ou un sifflet dont l’usage est interdit.", { "680 € d'amende", "Remise en conformité" })
            }
        },
        -- ====================================================================
        {
            id = "penal_transports",
            title = "Aérien, maritime et infrastructures",
            icon = "fas fa-plane-departure",
            description = "Aviation, navigation, drones, ports, aéroports et voies ferrées.",
            articles = {
                Infraction("TRA-001", DL, "Pilotage d'avion sans licence", "Piloter un avion sans licence de pilote valide.", { "22 500 € d'amende", "10 mois de prison (20 min)", "Saisie de l'aéronef" }),
                Infraction("TRA-002", DL, "Pilotage d'hélicoptère sans licence", "Piloter un hélicoptère sans licence valide.", { "22 500 € d'amende", "10 mois de prison (20 min)", "Saisie de l'aéronef" }),
                Infraction("TRA-003", DL, "Survol d'une zone interdite", "Pénétrer dans un espace aérien interdit (base militaire, prison, zone d'intervention).", { "18 000 € d'amende", "8 mois de prison (16 min)", "Suspension de la licence" }),
                Infraction("TRA-004", CT, "Vol à basse altitude", "Survoler une zone urbaine en dessous de l'altitude minimale autorisée.", { "4 500 € d'amende", "Suspension de la licence possible" }),
                Infraction("TRA-005", DL, "Atterrissage non autorisé", "Poser un aéronef dans un lieu non prévu à cet effet (route, toit, parc) hors urgence.", { "12 000 € d'amende", "5 mois de prison (10 min)", "Suspension de la licence" }),
                Infraction("TRA-006", DL, "Mise en danger aérienne", "Effectuer une manœuvre dangereuse à proximité de personnes, de bâtiments ou d'autres aéronefs.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Retrait de la licence" }),
                Infraction("TRA-007", CT, "Vol sans transpondeur ni contact radio", "Voler en ayant coupé son transpondeur ou sans contact avec la tour de contrôle.", { "4 500 € d'amende" }),
                Infraction("TRA-008", DL, "Vol d'aéronef", "Dérober un avion ou un hélicoptère.", { "37 500 € d'amende", "1 ans et 8 mois de prison (40 min)", "Restitution de l'aéronef" }),
                Infraction("TRA-009", CR, "Détournement d'aéronef", "Prendre le contrôle d'un aéronef par la force ou la menace.", { "120 000 € d'amende", "4 ans de prison (1 h 36)" }),
                Infraction("TRA-010", DL, "Largage illicite", "Larguer des marchandises, des colis ou des personnes depuis un aéronef sans autorisation.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Saisie de la cargaison" }),
                Infraction("TRA-011", CT, "Usage de drone en zone interdite", "Faire voler un drone au-dessus d'une zone sensible, d'une foule ou d'une intervention.", { "2 250 € d'amende", "Saisie du drone" }),
                Infraction("TRA-012", CT, "Navigation sans permis", "Piloter un bateau ou un jet-ski soumis à permis sans autorisation.", { "2 250 € d'amende", "Immobilisation de l'embarcation" }),
                Infraction("TRA-013", DL, "Navigation dangereuse", "Manœuvrer une embarcation en mettant en danger les baigneurs, passagers ou autres usagers.", { "9 000 € d'amende", "4 mois de prison (8 min)", "Suspension du permis" }),
                Infraction("TRA-014", CT, "Excès de vitesse en zone portuaire ou de baignade", "Dépasser la vitesse autorisée près d'un port, d'une plage ou d'une zone de baignade.", { "1 100 € d'amende" }),
                Infraction("TRA-015", DL, "Navigation en état d'ivresse", "Piloter une embarcation sous l'emprise de l'alcool ou de stupéfiants.", { "7 500 € d'amende", "4 mois de prison (8 min)", "Suspension du permis" }),
                Infraction("TRA-016", DL, "Abandon d'embarcation après accident", "Quitter les lieux d'un accident nautique sans porter assistance.", { "12 000 € d'amende", "6 mois de prison (12 min)" }),
                Infraction("TRA-017", DL, "Intrusion dans une zone aéroportuaire", "Pénétrer sans autorisation sur les pistes ou en zone réservée d'un aéroport.", { "9 000 € d'amende", "5 mois de prison (10 min)" }),
                Infraction("TRA-018", CT, "Intrusion dans une zone portuaire réservée", "Pénétrer sans autorisation dans une zone portuaire ou un terminal de fret.", { "2 250 € d'amende" }),
                Infraction("TRA-019", CT, "Circulation sur une voie ferrée", "Marcher, rouler ou stationner sur une voie ferrée hors passage autorisé.", { "1 500 € d'amende" }),
                Infraction("TRA-020", CR, "Sabotage d'un moyen de transport", "Endommager un véhicule, un train, un aéronef ou une infrastructure pour en compromettre la sécurité.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)", "Remboursement des dégâts" }),
                Infraction("TRA-021", DL, "Transport clandestin de marchandises", "Dissimuler des marchandises illégales ou non déclarées dans un moyen de transport.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Saisie de la cargaison" }),
                Infraction("TRA-022", DL, "Transport public sans licence", "Transporter des passagers contre rémunération sans licence (taxi clandestin, VTC illégal).", { "7 500 € d'amende", "Immobilisation du véhicule" })
            }
        },
        -- ====================================================================
        {
            id = "penal_numerique",
            title = "Numérique et communications",
            icon = "fas fa-laptop-code",
            description = "Piratage, données personnelles, fréquences radio et harcèlement en ligne.",
            articles = {
                Infraction("NUM-001", DL, "Accès frauduleux à un système", "Accéder ou se maintenir sans autorisation dans un système informatique.", { "18 000 € d'amende", "10 mois de prison (20 min)", "Saisie du matériel" }),
                Infraction("NUM-002", DL, "Altération de données", "Modifier, supprimer ou introduire frauduleusement des données dans un système.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Saisie du matériel" }),
                Infraction("NUM-003", CR, "Sabotage informatique", "Paralyser volontairement un système informatique essentiel (banque, hôpital, administration).", { "52 500 € d'amende", "2 ans de prison (48 min)", "Saisie du matériel" }),
                Infraction("NUM-004", CR, "Piratage d'un système des forces de l'ordre", "Pénétrer ou perturber un fichier ou un réseau de la police, de la justice ou des secours.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)", "Saisie du matériel" }),
                Infraction("NUM-005", DL, "Vol de données", "Copier ou détourner des données confidentielles ou personnelles.", { "22 500 € d'amende", "11 mois de prison (22 min)" }),
                Infraction("NUM-006", DL, "Fraude informatique", "Utiliser un système ou des données pour obtenir frauduleusement de l'argent.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Remboursement du préjudice" }),
                Infraction("NUM-007", DL, "Hameçonnage", "Envoyer de faux messages pour obtenir des identifiants, codes ou informations bancaires.", { "18 000 € d'amende", "10 mois de prison (20 min)" }),
                Infraction("NUM-008", DL, "Usurpation d'identité numérique", "Utiliser en ligne l'identité d'une personne pour lui nuire ou tromper autrui.", { "12 000 € d'amende", "6 mois de prison (12 min)" }),
                Infraction("NUM-009", DL, "Écoute des fréquences des forces de l'ordre", "Écouter, enregistrer ou diffuser les communications radio de la police ou des secours.", { "15 000 € d'amende", "8 mois de prison (16 min)", "Saisie du matériel" }),
                Infraction("NUM-010", DL, "Perturbation des fréquences radio", "Émettre volontairement sur une fréquence de service pour la brouiller ou tromper les agents.", { "18 000 € d'amende", "10 mois de prison (20 min)", "Saisie du matériel" }),
                Infraction("NUM-011", DL, "Interception de communications privées", "Intercepter ou enregistrer sans droit des appels ou messages privés.", { "15 000 € d'amende", "8 mois de prison (16 min)", "Saisie du matériel" }),
                Infraction("NUM-012", DL, "Divulgation de données personnelles", "Publier l'adresse, le numéro ou des informations privées d'une personne pour lui nuire.", { "15 000 € d'amende", "8 mois de prison (16 min)" }),
                Infraction("NUM-013", DL, "Diffusion d'images intimes sans consentement", "Diffuser des images ou vidéos à caractère intime d'une personne sans son accord.", { "22 500 € d'amende", "11 mois de prison (22 min)" }),
                Infraction("NUM-014", DL, "Harcèlement en ligne", "Envoyer de façon répétée des messages malveillants, menaçants ou humiliants.", { "9 000 € d'amende", "5 mois de prison (10 min)" }),
                Infraction("NUM-015", DL, "Diffusion de fausses informations dangereuses", "Diffuser sciemment une fausse information provoquant panique ou trouble grave.", { "12 000 € d'amende", "6 mois de prison (12 min)" }),
                Infraction("NUM-016", DL, "Détention d'outils de piratage", "Détenir sans motif légitime du matériel destiné au piratage (clé de hack, brouilleur, cloneur).", { "12 000 € d'amende", "6 mois de prison (12 min)", "Saisie du matériel" })
            }
        },
        -- ====================================================================
        {
            id = "penal_probite",
            title = "Administration et probité",
            icon = "fas fa-landmark",
            description = "Documents officiels, fonds publics, abus d'autorité et manquements des agents publics.",
            articles = {
                Infraction("ADM-001", DL, "Faux document administratif", "Fabriquer ou modifier une carte d'identité, un permis, une licence ou un document officiel.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Saisie des documents" }),
                Infraction("ADM-002", DL, "Usage de faux document administratif", "Présenter sciemment un document officiel falsifié.", { "12 000 € d'amende", "6 mois de prison (12 min)", "Saisie des documents" }),
                Infraction("ADM-003", DL, "Vente de faux documents", "Vendre ou fournir de faux papiers d'identité, permis ou licences.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Saisie du matériel" }),
                Infraction("ADM-004", CR, "Détournement de fonds publics", "Utiliser à des fins personnelles des fonds ou biens appartenant à l'État ou à une administration.", { "60 000 € d'amende", "2 ans de prison (48 min)", "Interdiction de fonction publique" }),
                Infraction("ADM-005", DL, "Prise illégale d'intérêts", "Participer à une décision publique dans laquelle on a un intérêt personnel.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Interdiction de fonction publique" }),
                Infraction("ADM-006", DL, "Favoritisme", "Accorder un avantage injustifié dans un marché public, un recrutement ou une décision.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Interdiction de fonction publique" }),
                Infraction("ADM-007", DL, "Concussion", "Agent public qui exige ou perçoit une somme qu'il sait ne pas être due.", { "30 000 € d'amende", "1 ans et 1 mois de prison (26 min)", "Restitution des sommes", "Interdiction de fonction publique" }),
                Infraction("ADM-008", DL, "Abus d'autorité", "Agent public qui utilise ses fonctions pour imposer une mesure illégale ou obtenir un avantage.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Sanction disciplinaire" }),
                Infraction("ADM-009", DL, "Violences illégitimes par un agent", "Agent public qui fait un usage de la force non nécessaire ou disproportionné.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Suspension de fonction" }),
                Infraction("ADM-010", DL, "Fuite d'informations opérationnelles", "Communiquer sans droit une information susceptible de compromettre une opération ou une enquête.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)", "Radiation" }),
                Infraction("ADM-011", DL, "Violation du secret professionnel", "Divulguer une information confidentielle obtenue dans le cadre de sa fonction.", { "12 000 € d'amende", "6 mois de prison (12 min)", "Sanction disciplinaire" }),
                Infraction("ADM-012", DL, "Destruction d'archives publiques", "Détruire, soustraire ou altérer un document détenu par une administration.", { "18 000 € d'amende", "10 mois de prison (20 min)" }),
                Infraction("ADM-013", CT, "Usage privé d'un véhicule de service", "Utiliser un véhicule ou du matériel de service à des fins personnelles.", { "3 750 € d'amende", "Sanction disciplinaire" }),
                Infraction("ADM-014", DL, "Négligence grave d'un agent public", "Manquer gravement à ses obligations en causant un dommage important.", { "12 000 € d'amende", "5 mois de prison (10 min)", "Sanction disciplinaire" }),
                Infraction("ADM-015", DL, "Fraude électorale", "Falsifier un vote, acheter des voix ou empêcher un électeur de voter.", { "30 000 € d'amende", "1 ans et 1 mois de prison (26 min)", "Inéligibilité" })
            }
        },
        -- ====================================================================
        {
            id = "penal_economie",
            title = "Commerce et travail",
            icon = "fas fa-briefcase",
            description = "Entreprises, licences, consommateurs, salariés et conditions de travail.",
            articles = {
                Infraction("ECO-001", CT, "Activité commerciale non déclarée", "Exercer une activité commerciale sans déclaration ni licence.", { "4 500 € d'amende", "Fermeture administrative possible" }),
                Infraction("ECO-002", DL, "Travail dissimulé", "Exercer ou faire exercer une activité sans les déclarations obligatoires.", { "15 000 € d'amende", "Fermeture administrative possible" }),
                Infraction("ECO-003", CT, "Non-paiement du salaire", "Refuser ou retarder volontairement le paiement d'un salaire dû.", { "4 500 € d'amende", "Paiement des sommes dues" }),
                Infraction("ECO-004", DL, "Harcèlement au travail", "Imposer à un salarié des agissements répétés dégradant ses conditions de travail.", { "15 000 € d'amende", "8 mois de prison (16 min)" }),
                Infraction("ECO-005", DL, "Mise en danger d'un salarié", "Faire travailler une personne sans les protections nécessaires face à un risque connu.", { "15 000 € d'amende", "6 mois de prison (12 min)", "Fermeture temporaire possible" }),
                Infraction("ECO-006", CR, "Travail forcé", "Contraindre une personne à travailler par la menace, la violence ou la confiscation de ses papiers.", { "60 000 € d'amende", "2 ans et 6 mois de prison (1 h)" }),
                Infraction("ECO-007", DL, "Entrave à un contrôle", "Empêcher ou gêner un contrôle d'un établissement par les autorités.", { "9 000 € d'amende", "4 mois de prison (8 min)" }),
                Infraction("ECO-008", CT, "Publicité mensongère", "Diffuser une publicité contenant de fausses informations.", { "4 500 € d'amende" }),
                Infraction("ECO-009", DL, "Vente de produits dangereux", "Vendre un produit en sachant qu'il présente un danger pour la santé.", { "18 000 € d'amende", "8 mois de prison (16 min)", "Retrait des produits" }),
                Infraction("ECO-010", CT, "Refus de délivrer une facture", "Refuser de remettre une facture ou un justificatif obligatoire.", { "1 500 € d'amende" }),
                Infraction("ECO-011", DL, "Entente sur les prix", "S'entendre avec des concurrents pour fixer artificiellement les prix.", { "30 000 € d'amende", "Fermeture administrative possible" }),
                Infraction("ECO-012", DL, "Exercice illégal d'une profession réglementée", "Exercer comme mécanicien agréé, armurier, avocat, notaire, agent immobilier... sans licence.", { "15 000 € d'amende", "6 mois de prison (12 min)", "Fermeture administrative" }),
                Infraction("ECO-013", CT, "Vente d'alcool sans licence", "Vendre des boissons alcoolisées sans licence de débit de boissons.", { "3 750 € d'amende", "Confiscation du stock" }),
                Infraction("ECO-014", CT, "Non-respect d'une fermeture administrative", "Ouvrir un établissement frappé d'une fermeture administrative.", { "7 500 € d'amende", "Prolongation de la fermeture" }),
                Infraction("ECO-015", DL, "Vente de contrefaçons de tabac ou d'alcool", "Vendre du tabac ou de l'alcool de contrebande ou contrefait.", { "12 000 € d'amende", "5 mois de prison (10 min)", "Confiscation du stock" })
            }
        },
        -- ====================================================================
        {
            id = "penal_sante",
            title = "Santé et secours",
            icon = "fas fa-kit-medical",
            description = "Professions médicales, secours et protection des patients.",
            articles = {
                Infraction("SAN-001", DL, "Exercice illégal de la médecine", "Réaliser des actes médicaux sans être médecin, infirmier ou secouriste diplômé.", { "22 500 € d'amende", "11 mois de prison (22 min)" }),
                Infraction("SAN-002", DL, "Clinique clandestine", "Soigner illégalement des blessés afin d'éviter leur signalement aux autorités.", { "30 000 € d'amende", "1 ans et 3 mois de prison (30 min)", "Saisie du matériel médical" }),
                Infraction("SAN-003", DL, "Violation du secret médical", "Divulguer une information médicale concernant un patient sans motif légal.", { "12 000 € d'amende", "5 mois de prison (10 min)", "Interdiction professionnelle" }),
                Infraction("SAN-004", DL, "Refus de soins urgents", "Refuser de prendre en charge un patient en urgence vitale alors que les moyens existent.", { "15 000 € d'amende", "8 mois de prison (16 min)" }),
                Infraction("SAN-005", DL, "Vol de matériel médical", "Dérober des médicaments, trousses de secours ou équipements hospitaliers.", { "12 000 € d'amende", "6 mois de prison (12 min)", "Restitution du matériel" }),
                Infraction("SAN-006", DL, "Détournement de médicaments", "Soustraire des médicaments destinés aux patients pour son usage ou la revente.", { "18 000 € d'amende", "10 mois de prison (20 min)", "Interdiction professionnelle" }),
                Infraction("SAN-007", DL, "Faux certificat médical", "Établir ou utiliser un certificat médical contenant de fausses informations.", { "12 000 € d'amende", "5 mois de prison (10 min)" }),
                Infraction("SAN-008", DL, "Entrave aux secours", "Empêcher ou gêner volontairement l'intervention d'une ambulance ou des pompiers.", { "15 000 € d'amende", "8 mois de prison (16 min)" }),
                Infraction("SAN-009", DL, "Agression dans un établissement de santé", "Commettre des violences ou dégradations dans un hôpital ou une clinique.", { "22 500 € d'amende", "1 ans et 1 mois de prison (26 min)" }),
                Infraction("SAN-010", DL, "Abandon de patient", "Interrompre une prise en charge sans relais alors que l'état du patient est dangereux.", { "15 000 € d'amende", "8 mois de prison (16 min)", "Interdiction professionnelle" }),
                Infraction("SAN-011", CR, "Trafic d'organes", "Prélever, acheter ou vendre des organes humains.", { "120 000 € d'amende", "4 ans de prison (1 h 36)" })
            }
        },
        -- ====================================================================
        {
            id = "penal_environnement",
            title = "Environnement et animaux",
            icon = "fas fa-leaf",
            description = "Pollution, chasse, pêche, espaces naturels et protection animale.",
            articles = {
                Infraction("ENV-001", CT, "Dépôt sauvage de déchets", "Abandonner des déchets hors d'un lieu autorisé.", { "2 250 € d'amende", "Remise en état" }),
                Infraction("ENV-002", DL, "Pollution des eaux", "Rejeter une substance polluante dans la mer, un lac, une rivière ou le réseau d'eau.", { "18 000 € d'amende", "8 mois de prison (16 min)", "Remise en état" }),
                Infraction("ENV-003", DL, "Pollution atmosphérique", "Libérer volontairement une substance toxique dans l'air.", { "15 000 € d'amende", "6 mois de prison (12 min)" }),
                Infraction("ENV-004", DL, "Incendie de forêt", "Provoquer volontairement ou par imprudence grave un feu dans un espace naturel.", { "30 000 € d'amende", "1 ans et 4 mois de prison (32 min)", "Remboursement des dégâts" }),
                Infraction("ENV-005", CT, "Feu interdit en espace naturel", "Allumer un feu ou un barbecue dans une zone naturelle où c'est interdit.", { "1 100 € d'amende" }),
                Infraction("ENV-006", CT, "Chasse sans permis", "Chasser sans permis de chasse valide.", { "3 750 € d'amende", "Saisie des armes" }),
                Infraction("ENV-007", CT, "Chasse hors zone ou hors période", "Chasser en dehors des zones ou périodes autorisées.", { "2 250 € d'amende", "Saisie du gibier" }),
                Infraction("ENV-008", DL, "Braconnage", "Tuer ou capturer une espèce protégée ou utiliser des moyens de chasse interdits.", { "15 000 € d'amende", "6 mois de prison (12 min)", "Saisie du matériel", "Retrait du permis de chasse" }),
                Infraction("ENV-009", DL, "Vente de gibier ou de peaux illégales", "Vendre de la viande, des peaux ou des trophées issus d'une chasse illégale.", { "12 000 € d'amende", "5 mois de prison (10 min)", "Confiscation des produits" }),
                Infraction("ENV-010", CT, "Pêche sans permis", "Pêcher sans permis de pêche valide.", { "1 100 € d'amende", "Saisie du matériel" }),
                Infraction("ENV-011", CT, "Pêche en zone protégée", "Pêcher dans une réserve ou avec un équipement interdit.", { "3 000 € d'amende", "Saisie du matériel", "Confiscation des prises" }),
                Infraction("ENV-012", DL, "Maltraitance animale", "Frapper, blesser ou priver un animal de soins, de nourriture ou d'eau.", { "12 000 € d'amende", "6 mois de prison (12 min)", "Confiscation de l'animal" }),
                Infraction("ENV-013", DL, "Acte de cruauté envers un animal", "Tuer ou torturer volontairement un animal domestique sans nécessité.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Interdiction de détenir un animal" }),
                Infraction("ENV-014", DL, "Combats d'animaux", "Organiser ou participer à des combats d'animaux.", { "22 500 € d'amende", "11 mois de prison (22 min)", "Confiscation des animaux" }),
                Infraction("ENV-015", CT, "Abandon d'animal", "Abandonner volontairement un animal domestique.", { "3 000 € d'amende", "Interdiction de détenir un animal" }),
                Infraction("ENV-016", DL, "Détention d'animal sauvage dangereux", "Détenir sans autorisation un fauve, un reptile venimeux ou un animal sauvage dangereux.", { "9 000 € d'amende", "Confiscation de l'animal" }),
                Infraction("ENV-017", DL, "Destruction d'un espace protégé", "Dégrader volontairement une réserve naturelle ou un site protégé.", { "15 000 € d'amende", "6 mois de prison (12 min)", "Remise en état" }),
                Infraction("ENV-018", DL, "Transport de matières dangereuses non déclaré", "Transporter des produits chimiques, explosifs ou toxiques sans déclaration ni sécurité.", { "18 000 € d'amende", "8 mois de prison (16 min)", "Immobilisation du véhicule" })
            }
        }
    }
}
