-- ============================================================================
-- CODE DE PROCÉDURE PÉNALE — Paris 93 RP
-- ----------------------------------------------------------------------------
-- Il n'existe pas de tribunal : les forces de l'ordre constatent l'infraction,
-- fixent la peine selon le Code pénal et l'exécutent (amende, incarcération).
-- Ce code encadre ce pouvoir pour garantir des sanctions justes et cohérentes.
--
-- Procedure(article, titre, description, { règles })
-- ============================================================================

local function Procedure(article, title, description, rules)
    return {
        article = article,
        title = title,
        description = description,
        rules = rules
    }
end

Config.LawCodes = Config.LawCodes or {}

Config.LawCodes[#Config.LawCodes + 1] = {
    id = "procedure",
    title = "Code de procédure pénale",
    icon = "fas fa-scale-balanced",
    description = "Règles encadrant les contrôles, interpellations, peines et incarcérations.",
    categories = {
        -- ====================================================================
        {
            id = "proc_principes",
            title = "Principes généraux",
            icon = "fas fa-book-open",
            description = "Fondements de l'action des forces de l'ordre et du Procureur de la République.",
            articles = {
                Procedure("PG-001", "Répartition des rôles", "Les forces de l'ordre constatent les infractions et rédigent la procédure ; le Procureur de la République (automatisé) fixe la peine ; les agents l'exécutent.", {
                    "Contraventions seules : l'agent dresse l'amende forfaitaire sur place, sans procédure CHEOPS.",
                    "Amendes forfaitaires délictuelles (AFD) : l'agent dresse l'amende sur place, sans procédure CHEOPS, sauf PV exigé par le Code pénal.",
                    "Délits et crimes : l'agent ouvre une procédure CHEOPS ; le Procureur fixe la peine (titre « Procureur de la République »).",
                    "Une peine non prévue par le Code pénal ne peut jamais être appliquée."
                }),
                Procedure("PG-002", "Légalité des peines", "Nul ne peut être sanctionné pour un fait qui n'est pas décrit dans le Code pénal au moment où il a été commis.", {
                    "L'agent doit citer la référence de chaque article appliqué (ex. : BIE-015, AUT-022).",
                    "En cas de doute sur la qualification, l'agent retient l'infraction la moins grave."
                }),
                Procedure("PG-003", "Présomption d'innocence", "Toute personne est présumée innocente tant que l'infraction n'a pas été constatée ou établie par des éléments concrets.", {
                    "Une sanction ne peut être prononcée que si l'agent a constaté les faits lui-même, ou s'il dispose de preuves (vidéo, témoignage d'agent, saisie, aveux).",
                    "Le simple témoignage d'un civil, sans autre élément, ne suffit pas à prononcer une peine de prison."
                }),
                Procedure("PG-004", "Proportionnalité", "La sanction doit être proportionnée à la gravité des faits, au comportement du suspect et à ses antécédents.", {
                    "Le Procureur applique le barème du Code pénal et le module selon les règles du titre « Calcul et application des peines ».",
                    "Aucune peine ne peut dépasser les plafonds fixés à l'article PE-006."
                }),
                Procedure("PG-005", "Classification des infractions", "Les infractions se divisent en quatre classes qui déterminent la procédure applicable.", {
                    "Contravention : amende uniquement, réglée sur place. Pas de garde à vue.",
                    "Amende forfaitaire délictuelle (AFD) : délit puni d'une amende forfaitaire réglée sur place, sans prison. Pas de garde à vue.",
                    "Délit : amende et/ou prison. La garde à vue est possible.",
                    "Crime : amende et prison. La garde à vue est obligatoire avant l'incarcération."
                }),
                Procedure("PG-006", "Flagrant délit", "L'infraction est flagrante lorsqu'elle se commet actuellement, vient de se commettre, ou lorsque le suspect est poursuivi ou trouvé en possession d'objets le liant aux faits.", {
                    "En flagrant délit, tout agent peut interpeller sans autorisation préalable.",
                    "Tout citoyen peut appréhender l'auteur d'un crime ou délit flagrant et doit le remettre immédiatement aux forces de l'ordre."
                }),
                Procedure("PG-007", "Prescription en jeu", "Une infraction non constatée et non enquêtée ne peut plus être poursuivie après un certain délai.", {
                    "Contravention : prescription à la fin de la session de jeu (reboot du serveur).",
                    "Délit : prescription au bout de 7 jours sans enquête ouverte.",
                    "Crime : aucune prescription si une enquête ou un avis de recherche est ouvert."
                }),
                Procedure("PG-008", "Unité de sanction", "Une même infraction ne peut être sanctionnée qu'une seule fois.", {
                    "Une personne déjà sanctionnée pour des faits ne peut pas l'être à nouveau par un autre agent pour les mêmes faits.",
                    "Un fait unique ne peut pas être qualifié deux fois (ex. : un vol à main armée n'est pas aussi un vol simple)."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_forces",
            title = "Forces de l'ordre et qualifications",
            icon = "fas fa-id-badge",
            description = "Services habilités et pouvoirs des APJ-A, APJ et OPJ.",
            articles = {
                Procedure("FO-001", "Services habilités", "Deux services exercent les missions de police et appliquent le présent code : la Police Nationale et la Police Municipale.", {
                    "Seuls les agents de ces deux services, en service et en tenue (ou en mission civile autorisée), peuvent contrôler, interpeller et sanctionner.",
                    "Chaque agent détient l'une des trois qualifications : APJ-A, APJ ou OPJ.",
                    "La qualification détermine ce que l'agent peut faire, quel que soit son service."
                }),
                Procedure("FO-002", "Police Nationale", "La Police Nationale est compétente sur l'ensemble du territoire et pour toutes les infractions.", {
                    "Elle dirige les affaires criminelles : crimes, crime organisé, trafic de stupéfiants et d'armes, terrorisme, braquages de banque.",
                    "Elle assure en priorité les transferts vers le pénitencier."
                }),
                Procedure("FO-003", "Police Municipale", "La Police Municipale est compétente sur l'ensemble du territoire, en priorité en ville, pour la sécurité du quotidien.", {
                    "Missions prioritaires : tranquillité et ordre publics, circulation routière, contraventions, délits flagrants, protection des bâtiments communaux.",
                    "Elle peut traiter toute infraction, y compris un crime, dans la limite des qualifications de ses agents.",
                    "Lorsqu'elle interpelle l'auteur d'un crime et qu'une patrouille de la Police Nationale est disponible, elle peut lui confier la suite de la procédure."
                }),
                Procedure("FO-004", "APJ-A — Agent de police judiciaire adjoint", "Qualification de base de tout agent assermenté.", {
                    "Contrôle d'identité, contrôle routier, dépistages, palpation de sécurité.",
                    "Constat et sanction des contraventions (amendes, points, fourrière).",
                    "Interpellation en flagrant délit, menottage et transport de la personne.",
                    "Fouille de véhicule avec l'accord du conducteur ou en flagrant délit.",
                    "Rédaction du PV d'interpellation (PVI)."
                }),
                Procedure("FO-005", "APJ — Agent de police judiciaire", "Agent confirmé disposant de pouvoirs d'enquête.", {
                    "Tous les pouvoirs de l'APJ-A.",
                    "Audition, identification (photos, empreintes).",
                    "Fouilles, perquisitions et saisies uniquement sur autorisation d'un OPJ, mentionnée au PV (FS-001).",
                    "Suspension de permis.",
                    "Rédaction des PV d'interpellation (PVI) et d'audition (PVA). Le placement en garde à vue relève de l'OPJ (GAV-001)."
                }),
                Procedure("FO-006", "OPJ — Officier de police judiciaire", "Officier responsable des procédures et garant de leur légalité.", {
                    "Tous les pouvoirs de l'APJ.",
                    "Placement en garde à vue et rédaction du PV de garde à vue (PVG) (GAV-001).",
                    "Fouilles, perquisitions et saisies, ou autorisation donnée à un APJ de les réaliser (FS-001).",
                    "Réquisitions adressées au Procureur : perquisition, saisie de fonds, réquisition téléphonique, avis de recherche (PRC-004).",
                    "Prolongation de garde à vue.",
                    "Fermeture administrative, interdiction de zone ou de contact, ordre de barrage ou de tir sur les pneus."
                }),
                Procedure("FO-007", "Absence d'agent qualifié", "Lorsqu'aucun agent de la qualification requise n'est en service, l'agent le plus qualifié présent peut exceptionnellement agir à sa place.", {
                    "Il doit le mentionner dans son rapport (PR-003)."
                }),
                Procedure("FO-008", "Direction d'une intervention", "Lors d'une intervention commune, la direction revient à l'OPJ présent ; s'il y en a plusieurs, à celui de la Police Nationale pour les affaires criminelles, et à celui du service arrivé en premier dans les autres cas.")
            }
        },
        -- ====================================================================
        {
            id = "proc_procureur",
            title = "Procureur de la République",
            icon = "fas fa-robot",
            description = "Suivi automatisé des procédures CHEOPS, fixation des peines et clôture des dossiers.",
            articles = {
                Procedure("PRC-001", "Saisine du Procureur", "Toute procédure ouverte dans CHEOPS est automatiquement suivie par le Procureur de la République, qui en rend compte sur le salon Discord dédié.", {
                    "Chaque procédure dispose de son fil de discussion, au numéro de la procédure.",
                    "Chaque PV ajouté, modifié ou supprimé y est signalé avec son rédacteur."
                }),
                Procedure("PRC-002", "Infractions et actes obligatoires", "L'agent indique les infractions dans le champ « infraction » de ses PV ; le Code pénal fixe pour chacune les actes de procédure obligatoires.", {
                    "Indiquer de préférence le code de chaque article (ex. : BIE-017, ARM-010) ou son nom exact (ex. : Escroquerie).",
                    "Le Procureur lit l'ensemble des PV et retient lui-même les infractions établies par les pièces : une infraction indiquée mais non démontrée n'est pas retenue, une infraction décrite mais non indiquée peut l'être.",
                    "Si un élément essentiel manque pour juger, le Procureur demande un complément d'enquête au rédacteur.",
                    "Contraventions, amendes forfaitaires délictuelles et délits mineurs (moins de 2 ans de prison) : aucune pièce obligatoire, sauf mention contraire du Code pénal. L'agent applique directement le barème : facture de l'amende et conduite au pénitencier.",
                    "Délits majeurs (2 ans de prison ou plus) et crimes : PVI (PV d'interpellation), PVG (PV de garde à vue) et PVA (PV d'audition) obligatoires. Certains délits graves sont désignés délits majeurs par le Code pénal quelle que soit leur peine (violences sur agent public, vente de stupéfiants, cambriolage d'habitation...).",
                    "En cas de doute, les agents peuvent interroger le Procureur dans son salon Discord : il indique la qualification, la peine et les pièces à rédiger.",
                    "Les pièces peuvent être rédigées dans n'importe quel ordre : le Procureur indique à chaque examen celles qui manquent encore.",
                    "Les agents peuvent échanger avec le Procureur dans le fil Discord de la procédure (précision, PV modifié, question) : il leur répond et réexamine le dossier.",
                    "Tant qu'un acte manque, le Procureur ne fixe pas la peine et mentionne le rédacteur concerné en lui indiquant l'acte à rédiger."
                }),
                Procedure("PRC-003", "Fixation de la peine", "Lorsque tous les actes obligatoires sont présents, le Procureur fixe la peine au barème du Code pénal et en informe les agents rédacteurs.", {
                    "Le Procureur attend quelques minutes sans nouvelle pièce avant de statuer, pour laisser l'agent terminer sa rédaction.",
                    "Tous les faits établis sont retenus et inscrits au casier, mais seule la peine du fait le plus grave est appliquée : les peines ne se cumulent pas (PE-001).",
                    "Récidive : infraction de même nature (même titre du Code pénal) jugée depuis moins de 7 jours : amende doublée pour une contravention, prison +50 % pour un délit ou un crime.",
                    "Circonstances ressortant des PV : aggravantes +25 % de prison (PE-003), atténuantes -25 % (PE-004), droits non notifiés -25 % (DR-001).",
                    "Les pièces obligatoires sont toujours exigées : aucun jugement n'est rendu tant qu'il en manque une. Pour les simples précisions, après deux demandes restées sans suite ou à la demande des agents dans le fil, le Procureur statue en l'état en déduisant les faits du récit des policiers.",
                    "Police Municipale : le rapport de mise à disposition (MAD) transmet le dossier au Procureur, qui statue en l'état.",
                    "Toute condamnation est inscrite au casier judiciaire de la personne.",
                    "Dossier transmis sans aucune infraction reconnue : classement sans suite."
                }),
                Procedure("PRC-004", "Réquisitions et ordonnances", "Les mesures d'enquête sont autorisées par ordonnance du Procureur : sur demande d'un agent, ou d'office lorsque la gravité des faits l'exige.", {
                    "Demande : par PV de réquisition dans CHEOPS, ou par message dans le fil Discord de la procédure (ex. « Je demande l'autorisation de perquisitionner le domicile de M. X »).",
                    "D'office : au vu du dossier (ex. trafic de stupéfiants d'ampleur), le Procureur ordonne lui-même les mesures nécessaires et en confie l'exécution à un OPJ de la procédure.",
                    "Chaque ordonnance porte un numéro (ORD-année-numéro), vise les biens réels de la personne (logements, véhicules) et est versée au dossier CHEOPS ; son original est publié dans le fil Discord.",
                    "Le titre du PV précise la mesure : perquisition, fouille de véhicule, saisie de véhicule, gel de fonds, géolocalisation, avis de recherche ou prolongation de garde à vue.",
                    "Le contenu décrit les faits et la nécessité de la mesure (quelques lignes au minimum).",
                    "Fouille et saisie de véhicule : APJ ou OPJ. Autres mesures : OPJ.",
                    "Gravité exigée au dossier : délit pour une fouille, délit puni de prison pour une perquisition, une saisie, une géolocalisation ou un avis de recherche, crime pour une prolongation de garde à vue.",
                    "Durée de validité : 10 min (prolongation de GAV), 30 min (fouille), 60 min (perquisition, saisies), 24 h (géolocalisation), 7 jours (avis de recherche).",
                    "Une perquisition sans l'accord de l'occupant, hors flagrant délit ou danger immédiat, exige cette autorisation (FS-003).",
                    "Contrôle de légalité : un PV de perquisition rédigé sans ordonnance valable à sa date est irrégulier ; ses constatations ne sont retenues que si le PV établit un flagrant délit ou l'accord de l'occupant."
                }),
                Procedure("PRC-005", "Exécution de la peine", "Les agents rédacteurs exécutent la peine fixée par le Procureur.", {
                    "Prison : conduire la personne au pénitencier pour la durée indiquée (1 an = 24 minutes).",
                    "Amende : émettre une facture du montant indiqué au nom de la personne.",
                    "Confiscations et restitutions : les réaliser comme indiqué."
                }),
                Procedure("PRC-006", "Clôture", "Après avoir statué, le Procureur rédige le jugement et clôture la procédure dans CHEOPS. Aucune pièce ne peut plus y être ajoutée."),
                Procedure("PRC-007", "Contestation", "Une décision du Procureur peut être contestée auprès du staff, qui peut l'annuler ou la réviser (RE-001).")
            }
        },
        -- ====================================================================
        {
            id = "proc_enquetes",
            title = "Cadres d'enquête et services enquêteurs",
            icon = "fas fa-magnifying-glass",
            description = "Enquête de flagrance, enquête préliminaire, saisine de la PJ, de la BR et de la BRI.",
            articles = {
                Procedure("EN-001", "Enquête de flagrance", "Lorsqu'une infraction vient de se commettre ou se commet, l'enquête est ouverte en flagrance : c'est le cadre de toute procédure ouverte par une interpellation.", {
                    "Durée : 2 heures à compter de l'ouverture de la procédure, prolongeable une fois par le Procureur pour un délit majeur ou un crime (EN-004).",
                    "Pouvoirs : interpellation, garde à vue, fouille et perquisition sans l'accord de l'occupant lorsqu'elles portent sur les faits flagrants.",
                    "À l'expiration, l'enquête se poursuit automatiquement en préliminaire (EN-005)."
                }),
                Procedure("EN-002", "Enquête préliminaire", "Hors flagrance (plainte, renseignement, constatation différée), l'enquête est conduite en préliminaire, sous la direction du Procureur.", {
                    "Durée : 72 heures, avec un compte rendu attendu des enquêteurs ; le Procureur relance le service saisi sans nouvelle pièce.",
                    "Une perquisition ou une saisie suppose l'accord écrit de l'occupant, ou une ordonnance du Procureur (PRC-004).",
                    "À l'échéance, le Procureur statue sur les éléments réunis."
                }),
                Procedure("EN-003", "Services enquêteurs", "Le Procureur saisit le service enquêteur adapté aux faits ; les services sont des unités de la Police Nationale (équipages CHEOPS).", {
                    "Sécurité publique (commissariat) : délits courants et petite délinquance.",
                    "BR (Brigade de répression) : vols aggravés, cambriolages, vols de véhicules en série, recels.",
                    "BRI (Brigade de recherche et d'intervention) : criminalité organisée, trafic de stupéfiants d'ampleur, vols à main armée, prises d'otage, armes.",
                    "PJ (Police judiciaire) : homicides, atteintes graves aux personnes, délinquance financière, affaires complexes.",
                    "La saisine prend la forme d'une ordonnance publiée dans le fil de la procédure ; un OPJ peut aussi demander la saisine d'un service dans le fil."
                }),
                Procedure("EN-004", "Prolongation de la flagrance", "Un OPJ peut demander au Procureur, dans le fil de la procédure, la prolongation de la flagrance pour 2 heures supplémentaires.", {
                    "Conditions : délit puni d'au moins 2 ans de prison ou crime, et investigations en cours qui le justifient.",
                    "Une seule prolongation est possible."
                }),
                Procedure("EN-005", "Bascule en préliminaire", "À l'expiration de la flagrance, le Procureur informe les enquêteurs que l'enquête se poursuit en préliminaire.", {
                    "Les actes coercitifs (perquisition sans accord, saisie) exigent alors une ordonnance du Procureur.",
                    "Une perquisition réalisée hors flagrance sans ordonnance ni accord de l'occupant est irrégulière (PRC-004)."
                }),
                Procedure("EN-006", "Techniques d'enquête DNPJ", "Les applications DNPJ de la tablette CHEOPS sont réservées aux personnels habilités (BRI, Section de Recherches, magistrats) et mises en œuvre sur ordonnance du Procureur, demandée par un OPJ dans le fil de la procédure.", {
                    "Mise sous écoute d'une ligne (Géoloc, onglet Écoute) : enregistrement des appels et SMS à partir de la pose, 7 jours au plus ; délit puni de prison ou crime. Il n'existe pas d'écoute audio en direct.",
                    "Géolocalisation d'une ligne (Géoloc) : zone approximative par triangulation, si le titulaire porte son téléphone ; balise GPS (Balises) : suivi d'un véhicule balisé.",
                    "Tracfin (comptes, relevés, virements, transactions suspectes), Pharos (comptes Birdy, InstaPic, Trendy) et enquête patrimoniale (Garage, Propriétés) : sur ordonnance, pour tout délit.",
                    "Le mandat d'arrêt, le mandat d'amener et l'avis de recherche visent une personne en fuite ou introuvable : ils sont sans objet contre une personne interpellée."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_plaintes_affaires",
            title = "Plaintes, affaires, mandats et détention",
            icon = "fas fa-folder-tree",
            description = "Orientation des plaintes par le parquet, jonction des procédures d'un même réseau, mandats et détention provisoire.",
            articles = {
                Procedure("PL-001", "Orientation des plaintes", "Chaque plainte déposée au Centre de recueil des plaintes (CRI) est examinée par le Procureur, qui en décide l'orientation.", {
                    "Enquête préliminaire confiée à un service (commissariat, BR, BRI ou PJ) avec des instructions d'enquête.",
                    "Convocation de l'auteur pour audition lorsqu'il est identifié et que les faits sont simples.",
                    "Classement sans suite lorsque les faits ne constituent aucune infraction ou qu'aucune piste n'existe.",
                    "La décision est notée dans la chronologie de la plainte (CHEOPS > PLAINTES) et publiée dans le fil de la procédure."
                }),
                Procedure("PL-002", "Suite de l'enquête sur plainte", "Le Procureur ne statue sur une procédure ouverte par plainte qu'après les premiers actes des enquêteurs (audition, constatations, interpellation).", {
                    "Les pièces obligatoires du Code pénal restent exigées si un auteur est poursuivi pour un délit majeur ou un crime.",
                    "À l'échéance de l'enquête préliminaire, le Procureur statue sur les éléments réunis (EN-002)."
                }),
                Procedure("AF-001", "Jonction de procédures", "Un OPJ peut demander au Procureur de joindre plusieurs procédures relevant d'un même réseau ou de faits connexes (ex. « Je demande la jonction avec la procédure 2026/750 »).", {
                    "Les procédures jointes forment une affaire (AFF-année-numéro) ; le Procureur tient compte de l'ensemble du dossier dans chacune d'elles.",
                    "Chaque procédure reste jugée séparément, pour la personne qu'elle concerne."
                }),
                Procedure("AF-002", "Mandats", "Le Procureur décerne un mandat, sur demande d'un OPJ ou d'office, contre une personne en fuite ou introuvable.", {
                    "Mandat d'amener : la personne est conduite devant l'OPJ de la procédure pour être entendue.",
                    "Mandat d'arrêt : la personne est interpellée et placée en garde à vue (délit puni de prison ou crime).",
                    "Tout mandat est inscrit automatiquement au Fichier des personnes recherchées (FPR) ; l'inscription est levée au jugement ou au classement.",
                    "Mandat de dépôt : délivré automatiquement contre une personne condamnée à de la prison qui n'a pas été conduite au pénitencier ; il est levé à l'incarcération.",
                    "Personne recherchée interpellée : le Procureur demande aux agents, dans le fil de la procédure, de prendre la fiche FPR en compte. Elle est clôturée s'ils répondent OUI, elle reste active sinon."
                }),
                Procedure("AF-003", "Détention provisoire", "Pour un délit majeur ou un crime, le Procureur peut ordonner que la personne soit placée au pénitencier dans l'attente du jugement.", {
                    "Motifs : risque de fuite, de pression sur les témoins, de concertation avec les complices ou de réitération.",
                    "La durée passée en détention provisoire est déduite de la peine de prison prononcée (1 mois = 2 min).",
                    "Elle prend fin au jugement, ou à l'échéance de l'enquête si aucune décision n'est rendue."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_controle",
            title = "Contrôles et interpellations",
            icon = "fas fa-hand",
            description = "Contrôle d'identité, palpation, contrôle routier et interpellation.",
            articles = {
                Procedure("CI-001", "Contrôle d'identité", "Un agent peut contrôler l'identité d'une personne lorsqu'il existe une raison plausible de soupçonner une infraction, ou dans une zone faisant l'objet d'une opération de contrôle.", {
                    "L'agent se présente (service, qualification, matricule) avant le contrôle.",
                    "La personne doit présenter une pièce d'identité ou décliner son identité.",
                    "Nom d'une autre personne donné lors du contrôle : AUT-018. Faux document présenté : AUT-028. Résistance violente : AUT-019. Refus de décliner son identité : AUT-030."
                }),
                Procedure("CI-002", "Palpation de sécurité", "La palpation est une recherche superficielle par-dessus les vêtements, destinée à s'assurer qu'une personne ne porte pas d'arme.", {
                    "Elle est autorisée en cas de soupçon de port d'arme, avant tout transport dans un véhicule de service et avant toute mise en cellule.",
                    "Elle ne permet pas de fouiller les poches ni les sacs ; un objet suspect découvert justifie une fouille (FS-001)."
                }),
                Procedure("CI-003", "Contrôle routier", "Tout conducteur peut être contrôlé à tout moment par les forces de l'ordre.", {
                    "Le conducteur doit s'arrêter, couper le moteur et garder les mains visibles.",
                    "Il doit présenter permis, carte grise et attestation d'assurance.",
                    "Les agents peuvent procéder à un dépistage d'alcool ou de stupéfiants en cas d'accident, d'infraction ou de comportement suspect."
                }),
                Procedure("CI-004", "Sommations", "Avant toute interpellation, sauf danger immédiat, l'agent annonce clairement sa qualité et ses ordres.", {
                    "Formule recommandée : « Police ! Ne bougez plus ! » puis l'ordre précis (mains en l'air, à genoux, etc.).",
                    "Conducteur qui refuse de s'arrêter : AUT-022, ou AUT-023 s'il met autrui en danger. Résistance violente : AUT-019, ou AUT-020 avec une arme."
                }),
                Procedure("CI-005", "Interpellation", "L'interpellation consiste à priver une personne de sa liberté d'aller et venir en vue de la sanctionner ou de l'entendre.", {
                    "L'agent annonce à la personne qu'elle est interpellée et le motif principal.",
                    "La personne est palpée, menottée si nécessaire, puis ses droits lui sont notifiés (DR-001).",
                    "Pour une contravention seule, l'interpellation n'est pas nécessaire : l'amende est remise sur place."
                }),
                Procedure("CI-006", "Menottage", "Le menottage est réservé aux personnes considérées comme dangereuses pour autrui ou pour elles-mêmes, ou susceptibles de prendre la fuite.", {
                    "Il est obligatoire pour tout transport vers le commissariat ou la prison pour un délit ou un crime.",
                    "Les menottes doivent être retirées lorsque la personne est placée en cellule ou libérée."
                }),
                Procedure("CI-007", "Transport d'une personne interpellée", "Toute personne interpellée est transportée à l'arrière d'un véhicule de service, menottée, après palpation.", {
                    "Un agent doit pouvoir surveiller la personne pendant le transport.",
                    "La personne doit être conduite directement au commissariat, à l'hôpital ou au pénitencier, sans détour."
                }),
                Procedure("CI-008", "Avis de recherche", "Un OPJ peut émettre un avis de recherche contre une personne identifiée comme auteur d'un délit ou d'un crime.", {
                    "L'avis précise l'identité, les faits reprochés et les articles visés.",
                    "Tout agent qui croise une personne recherchée peut l'interpeller sans nouveau flagrant délit.",
                    "L'avis est levé dès que la personne a purgé sa peine."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_force",
            title = "Usage de la force et des armes",
            icon = "fas fa-hand-fist",
            description = "Escalade de la force, légitime défense et emploi des armes de service.",
            articles = {
                Procedure("UF-001", "Principe de nécessité", "L'usage de la force n'est autorisé que lorsqu'il est absolument nécessaire et strictement proportionné à la menace.", {
                    "La force cesse dès que la menace a disparu (personne maîtrisée, menottée ou qui se rend).",
                    "Tout usage injustifié expose l'agent à l'article ADM-009."
                }),
                Procedure("UF-002", "Échelle de la force", "L'agent adapte sa réponse selon le comportement de la personne.", {
                    "1. Présence et injonctions verbales.",
                    "2. Contrôle physique (saisie, amenée au sol, menottage).",
                    "3. Armes intermédiaires (matraque, taser, gaz lacrymogène) face à une résistance active.",
                    "4. Arme à feu uniquement face à une menace mortelle immédiate."
                }),
                Procedure("UF-003", "Usage de l'arme à feu", "L'agent ne peut faire feu qu'en état de légitime défense, pour lui ou pour autrui, face à une menace actuelle de mort ou de blessure grave.", {
                    "Une personne qui pointe ou utilise une arme contre un agent ou un civil constitue une menace mortelle.",
                    "Il est interdit de tirer sur une personne qui fuit sans représenter de danger immédiat.",
                    "Les tirs d'avertissement sont interdits en zone urbaine."
                }),
                Procedure("UF-004", "Tir sur véhicule", "Il est interdit de tirer sur un véhicule en mouvement, sauf si ses occupants ouvrent le feu ou si le véhicule est utilisé comme arme contre des personnes.", {
                    "Viser les pneus n'est autorisé que sur ordre d'un OPJ et hors zone densément peuplée."
                }),
                Procedure("UF-005", "Légitime défense des civils", "N'est pas punissable la personne qui accomplit un acte de défense nécessaire et proportionné face à une agression injuste, actuelle, contre elle-même ou autrui.", {
                    "La riposte doit avoir lieu au moment de l'agression, pas après.",
                    "L'agent apprécie la légitime défense sur place ; s'il la retient, aucune sanction n'est prononcée pour l'acte de défense.",
                    "La légitime défense ne couvre pas la détention illégale de l'arme utilisée."
                }),
                Procedure("UF-006", "Assistance médicale après usage de la force", "Toute personne blessée lors d'une intervention doit bénéficier de soins dans les meilleurs délais.", {
                    "Les secours sont appelés dès que la zone est sécurisée.",
                    "Une personne gravement blessée est transportée à l'hôpital avant toute garde à vue ou incarcération."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_poursuite",
            title = "Poursuites et véhicules",
            icon = "fas fa-car-burst",
            description = "Courses-poursuites, immobilisations, fourrière et saisie de véhicules.",
            articles = {
                Procedure("PV-001", "Déclenchement d'une poursuite", "Une poursuite peut être engagée lorsqu'un conducteur refuse d'obtempérer ou qu'un suspect fuit après une infraction.", {
                    "Les agents annoncent la poursuite sur la radio (direction, véhicule, plaque, motif).",
                    "Gyrophares et sirène sont obligatoires pendant toute la poursuite."
                }),
                Procedure("PV-002", "Arrêt d'une poursuite", "La poursuite doit être abandonnée lorsque le danger qu'elle crée devient supérieur à l'intérêt d'interpeller le suspect.", {
                    "L'OPJ dirigeant l'intervention peut ordonner l'arrêt à tout moment.",
                    "Le suspect identifié peut faire l'objet d'un avis de recherche (CI-008)."
                }),
                Procedure("PV-003", "Techniques d'immobilisation", "Pour stopper un véhicule en fuite, les agents peuvent employer des techniques d'immobilisation encadrées.", {
                    "Manœuvre de déstabilisation (PIT) : uniquement à vitesse modérée et hors zone fréquentée.",
                    "Herse : posée en amont, en informant les autres unités.",
                    "Barrage routier : uniquement sur ordre d'un OPJ, avec une voie d'échappement pour les civils."
                }),
                Procedure("PV-004", "Mise en fourrière", "Un véhicule peut être envoyé en fourrière lorsque le Code pénal le prévoit, lorsqu'il gêne la circulation ou lorsque le conducteur ne peut pas le conduire légalement.", {
                    "Le propriétaire récupère son véhicule à la fourrière après paiement des frais.",
                    "La mise en fourrière n'est pas une saisie : le véhicule reste la propriété de son titulaire."
                }),
                Procedure("PV-005", "Saisie de véhicule", "La saisie définitive d'un véhicule n'est possible que lorsque le Code pénal la mentionne explicitement.", {
                    "Elle concerne notamment le trafic, le rodéo, les courses de rue, le refus d'obtempérer aggravé et les fausses plaques.",
                    "La saisie est décidée par un APJ ou un OPJ et inscrite dans le rapport.",
                    "Un véhicule volé n'est jamais saisi : il est restitué à son propriétaire."
                }),
                Procedure("PV-006", "Retrait de points et suspension de permis", "Les points et suspensions de permis sont appliqués par l'agent ayant constaté l'infraction routière.", {
                    "Le permis compte 12 points. À 0 point, il est annulé.",
                    "Suspension : 24 heures en jeu pour une première fois, 72 heures en cas de récidive.",
                    "Le conducteur suspendu ne peut repartir au volant : le véhicule est confié à un passager titulaire du permis ou envoyé en fourrière."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_droits",
            title = "Droits de la personne interpellée",
            icon = "fas fa-user-check",
            description = "Droits notifiés à toute personne interpellée ou placée en garde à vue.",
            articles = {
                Procedure("DR-001", "Notification des droits", "Les droits sont notifiés oralement à la personne dès son interpellation, ou dès qu'elle est en état de les comprendre.", {
                    "Formule : « Vous êtes interpellé pour [motif]. Vous avez le droit de garder le silence. Tout ce que vous direz pourra être retenu contre vous. Vous avez droit à un avocat et à une assistance médicale. Avez-vous compris vos droits ? »",
                    "Une interpellation sans notification des droits entraîne une réduction de 25 % de la peine de prison prononcée."
                }),
                Procedure("DR-002", "Droit au silence", "La personne interpellée a le droit de ne pas répondre aux questions.", {
                    "Le silence ne peut pas être considéré comme un aveu ni comme une circonstance aggravante."
                }),
                Procedure("DR-003", "Droit à un avocat", "La personne peut demander l'assistance d'un avocat pendant la garde à vue.", {
                    "L'avocat doit se présenter dans un délai de 10 minutes après la demande ; passé ce délai, la procédure continue sans lui.",
                    "L'avocat peut assister à l'audition, consulter les faits reprochés et formuler des observations sur la peine.",
                    "L'avocat ne peut pas empêcher l'application de la sanction ; il peut seulement demander une réduction ou un recours (RE-001)."
                }),
                Procedure("DR-004", "Droit à une assistance médicale", "La personne blessée ou souffrante a droit à être examinée par un médecin ou un ambulancier.", {
                    "Une personne blessée par balle ou inconsciente est toujours conduite à l'hôpital avant le commissariat."
                }),
                Procedure("DR-005", "Droit de connaître les faits reprochés", "La personne doit être informée de chaque infraction retenue contre elle et de la sanction correspondante avant son incarcération.", {
                    "L'agent annonce la liste des articles, le total des amendes et la durée totale de prison."
                }),
                Procedure("DR-006", "Interdiction des traitements dégradants", "Il est interdit d'humilier, de menacer ou de violenter une personne interpellée.", {
                    "Toute violation expose l'agent aux articles ADM-008 et ADM-009."
                }),
                Procedure("DR-007", "Restitution des effets personnels", "Les effets personnels non saisis sont rendus à la personne à sa libération.", {
                    "Les objets illégaux (armes, stupéfiants, argent sale, outils d'effraction) ne sont jamais restitués."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_gav",
            title = "Garde à vue et audition",
            icon = "fas fa-door-closed",
            description = "Placement en cellule, durée, audition et fin de la garde à vue.",
            articles = {
                Procedure("GAV-001", "Placement en garde à vue", "La garde à vue permet de retenir au commissariat ou au poste de Police Municipale une personne soupçonnée d'un délit ou d'un crime le temps de l'entendre et de fixer sa peine.", {
                    "Seul un OPJ peut placer une personne en garde à vue et rédiger le PV de garde à vue (PVG). Un APJ qui interpelle présente la personne à l'OPJ.",
                    "Elle est interdite pour une contravention seule.",
                    "Elle est obligatoire pour un crime avant le transfert au pénitencier."
                }),
                Procedure("GAV-002", "Durée de la garde à vue", "La garde à vue ne peut excéder 20 minutes en jeu.", {
                    "Elle peut être prolongée de 20 minutes sur autorisation du Procureur, demandée par un OPJ, pour un crime ou une enquête complexe.",
                    "À l'expiration du délai, la personne est soit sanctionnée, soit libérée."
                }),
                Procedure("GAV-003", "Audition", "La personne est entendue dans une salle d'interrogatoire sur les faits reprochés.", {
                    "L'audition peut être enregistrée.",
                    "Les aveux obtenus par la violence, la menace ou la promesse d'une peine réduite non respectée sont nuls."
                }),
                Procedure("GAV-004", "Coopération", "La personne qui reconnaît les faits, aide à retrouver des complices ou des objets volés peut bénéficier d'une réduction de peine (voir PE-004)."),
                Procedure("GAV-005", "Identification", "Pendant la garde à vue, les agents peuvent prendre la photographie, les empreintes et vérifier les antécédents de la personne.", {
                    "Le refus de décliner son identité est sanctionné (AUT-030) ; une résistance violente relève de la rébellion (AUT-019)."
                }),
                Procedure("GAV-006", "Fin de la garde à vue", "La garde à vue prend fin par la libération, le paiement de l'amende ou le transfert au pénitencier.", {
                    "Si les éléments sont insuffisants, la personne est libérée sans sanction et ses effets lui sont rendus."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_fouilles",
            title = "Fouilles, perquisitions et saisies",
            icon = "fas fa-magnifying-glass",
            description = "Fouille de personne, de véhicule, perquisition de domicile et saisie de biens : réservées aux OPJ, ou aux APJ sur autorisation d'un OPJ.",
            articles = {
                Procedure("FS-001", "Fouille de personne", "La fouille complète (poches, sacs, inventaire) est autorisée sur une personne interpellée pour un délit ou un crime, ou lorsque la palpation a révélé un objet suspect.", {
                    "Toute fouille, perquisition ou saisie est réalisée par un OPJ, ou par un APJ sur autorisation d'un OPJ mentionnée au PV.",
                    "Elle est réalisée de préférence par un agent du même sexe.",
                    "Tout objet découvert est inventorié dans le rapport."
                }),
                Procedure("FS-002", "Fouille de véhicule", "La fouille d'un véhicule est autorisée avec l'accord du conducteur, en cas de flagrant délit, ou lorsqu'il existe un indice sérieux (odeur, objet visible, arme aperçue, véhicule recherché).", {
                    "Réalisée par un OPJ, ou par un APJ sur autorisation d'un OPJ (FS-001).",
                    "Le refus du conducteur n'empêche pas la fouille s'il existe un indice sérieux.",
                    "Le coffre et la boîte à gants font partie du véhicule."
                }),
                Procedure("FS-003", "Perquisition de domicile", "L'entrée dans un domicile sans l'accord de l'occupant n'est possible que dans les cas suivants.", {
                    "Flagrant délit ou poursuite d'un suspect qui se réfugie dans le logement.",
                    "Danger immédiat pour une personne (cris, coups de feu, otage).",
                    "Autorisation du Procureur, demandée par PV de réquisition (PRC-004), mentionnant l'adresse et le motif."
                }),
                Procedure("FS-004", "Perquisition d'entreprise", "La perquisition d'un local professionnel suit les mêmes règles que le domicile.", {
                    "Le gérant est prévenu et peut assister à la perquisition.",
                    "Les documents comptables peuvent être saisis en cas de soupçon de blanchiment ou de fraude."
                }),
                Procedure("FS-005", "Saisie", "Sont saisis tous les objets illégaux, les produits de l'infraction et les biens mentionnés dans la sanction.", {
                    "Armes illégales, stupéfiants, argent sale, outils d'effraction, faux documents.",
                    "Les objets saisis sont déposés au casier des preuves ou détruits sur ordre d'un OPJ.",
                    "Il est strictement interdit à un agent de conserver un objet saisi (ADM-004)."
                }),
                Procedure("FS-006", "Saisie de fonds", "L'argent liquide dont la personne ne peut justifier l'origine, ou provenant manifestement d'une infraction, est saisi en totalité.", {
                    "Argent sale, sommes importantes trouvées avec des stupéfiants ou des armes.",
                    "Le montant saisi est inscrit dans le rapport."
                }),
                Procedure("FS-007", "Restitution des biens volés", "Les biens volés retrouvés sont restitués à leur propriétaire dès que possible."),
                Procedure("FS-008", "Nullité des preuves", "Les objets découverts lors d'une fouille ou d'une perquisition illégale ne peuvent pas servir à sanctionner la personne.", {
                    "Les objets illégaux restent cependant saisis."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_peines",
            title = "Calcul et application des peines",
            icon = "fas fa-calculator",
            description = "Méthode de calcul, non-cumul des peines, circonstances, récidive et plafonds.",
            articles = {
                Procedure("PE-001", "Méthode de calcul et non-cumul", "Tous les faits établis sont retenus, mais seule la sanction du fait le plus grave est appliquée : les amendes et les peines de prison ne s'additionnent jamais.", {
                    "1. Lister toutes les infractions constatées avec leurs références : elles figurent toutes au jugement et au casier.",
                    "2. Retenir la sanction du fait le plus grave : crime avant délit, délit avant amende forfaitaire délictuelle, puis contravention, puis la plus longue peine de prison, puis la plus forte amende.",
                    "Exemple : conduite sans permis (AFD, 2 750 €) et refus d'obtempérer (8 mois, 11 250 €) : seule la peine du refus d'obtempérer est appliquée.",
                    "3. Appliquer les circonstances aggravantes (PE-003), atténuantes (PE-004) et la récidive (PE-005).",
                    "4. Vérifier les plafonds (PE-006).",
                    "5. Annoncer la peine à la personne puis l'exécuter."
                }),
                Procedure("PE-002", "Équivalence de la prison", "Les peines du Code pénal sont exprimées en mois et en années de prison ferme ; la durée réelle en jeu est indiquée entre parenthèses.", {
                    "1 an de prison ferme = 24 minutes de détention en jeu.",
                    "1 mois de prison ferme = 2 minutes en jeu.",
                    "Exemple : 2 ans et 6 mois = 1 h au pénitencier ; 18 mois = 36 minutes."
                }),
                Procedure("PE-003", "Circonstances aggravantes", "La peine de prison peut être augmentée de 25 % maximum lorsque l'une des circonstances suivantes est établie.", {
                    "Faits commis contre un agent public, un mineur ou une personne vulnérable.",
                    "Faits commis en réunion, en bande organisée ou en portant des signes d'appartenance à un gang.",
                    "Faits commis avec le visage dissimulé ou à proximité d'une école, d'un hôpital ou d'un bâtiment public.",
                    "Comportement violent, insultant ou non coopératif durant toute la procédure.",
                    "Les circonstances aggravantes ne se cumulent pas : l'augmentation reste plafonnée à 25 %."
                }),
                Procedure("PE-004", "Circonstances atténuantes", "La peine de prison peut être réduite de 25 % maximum lorsque l'une des circonstances suivantes est établie.", {
                    "Reddition volontaire ou absence de résistance lors de l'interpellation.",
                    "Aveux complets et coopération pendant l'audition.",
                    "Aide apportée à l'enquête (complices, lieu des objets volés, restitution).",
                    "Première infraction (casier vierge).",
                    "Les réductions ne se cumulent pas au-delà de 25 %, sauf la réduction de DR-001 pour défaut de notification des droits."
                }),
                Procedure("PE-005", "Récidive", "Il y a récidive lorsque la personne commet de nouveau une infraction de même nature dans les 7 jours suivant sa dernière sanction.", {
                    "En cas de récidive, l'amende est doublée pour les contraventions.",
                    "Pour les délits et crimes, la prison est augmentée de 50 %.",
                    "La récidive est vérifiée dans le casier judiciaire de la personne."
                }),
                Procedure("PE-006", "Plafonds", "Quel que soit le nombre d'infractions, la peine prononcée lors d'une même interpellation ne peut dépasser les plafonds suivants.", {
                    "Prison : 5 ans maximum (soit 2 h en jeu).",
                    "Amende : 450 000 € maximum.",
                    "Les saisies de biens, de fonds et de véhicules ne sont pas comptées dans le plafond d'amende."
                }),
                Procedure("PE-007", "Tentative et complicité", "La tentative et la complicité sont sanctionnées comme l'infraction elle-même, sauf lorsque le Code pénal prévoit un article spécifique.", {
                    "L'agent peut appliquer une réduction de 25 % lorsque la tentative a échoué de façon précoce."
                }),
                Procedure("PE-008", "Infraction unique pour un même fait", "Lorsqu'un même acte correspond à plusieurs articles, seul l'article le plus grave et le plus précis est retenu.", {
                    "Exemple : un braquage de banque n'est pas cumulé avec « vol avec violence » ni « vol simple ».",
                    "En revanche, des actes distincts (braquage, puis refus d'obtempérer, puis tir sur agent) sont tous retenus ; seule la peine du plus grave est appliquée (PE-001)."
                }),
                Procedure("PE-009", "Autorité qui fixe la peine", "Les peines de prison et les amendes délictuelles ou criminelles sont fixées exclusivement par le Procureur de la République (PRC-003).", {
                    "Seules les amendes forfaitaires des contraventions et les amendes forfaitaires délictuelles sont dressées directement par l'agent.",
                    "Un agent ne peut ni alourdir ni alléger la peine fixée par le Procureur."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_amendes",
            title = "Amendes et paiement",
            icon = "fas fa-file-invoice-dollar",
            description = "Émission, paiement, majoration et non-paiement des amendes.",
            articles = {
                Procedure("AM-001", "Émission de l'amende", "L'amende est émise par l'agent via le système de facturation officiel, au nom de la personne sanctionnée.", {
                    "La facture mentionne les références des articles et le montant total.",
                    "Les fonds sont versés au trésor public, jamais à l'agent."
                }),
                Procedure("AM-002", "Amende forfaitaire", "Pour une contravention ou une amende forfaitaire délictuelle seule, l'amende est remise sur place et la personne est laissée libre.", {
                    "L'agent peut se limiter à un avertissement pour une contravention mineure lorsque la personne est coopérative."
                }),
                Procedure("AM-003", "Paiement", "L'amende doit être réglée immédiatement, en liquide ou par virement bancaire.", {
                    "Pour un délit ou un crime, l'amende est payée avant le transfert au pénitencier."
                }),
                Procedure("AM-004", "Non-paiement", "Lorsque la personne ne peut pas ou refuse de payer, l'amende est convertie en prison.", {
                    "Conversion : 1 mois de prison supplémentaire (2 min) par tranche de 7 500 € non payés.",
                    "La conversion ne peut pas ajouter plus de 1 an de prison (24 min), ni dépasser le plafond de 5 ans."
                }),
                Procedure("AM-005", "Sanctions accessoires", "Certaines mentions du Code pénal (fourrière, retrait de points, suspension, interdiction de contact, fermeture administrative) s'appliquent en plus de l'amende et de la prison.", {
                    "Une fermeture administrative est prononcée par un OPJ, pour une durée maximale de 72 heures en jeu.",
                    "Une interdiction de contact ou de zone est inscrite au casier et dure 7 jours maximum."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_incarceration",
            title = "Incarcération et transfert",
            icon = "fas fa-building-lock",
            description = "Transfert au pénitencier, exécution de la peine et libération.",
            articles = {
                Procedure("IN-001", "Transfert au pénitencier", "La personne condamnée à une peine de prison est transportée directement au pénitencier par les agents.", {
                    "Elle est palpée, menottée et escortée par au moins un agent.",
                    "Pour une personne considérée comme dangereuse ou membre d'un gang, l'escorte comprend au moins deux unités."
                }),
                Procedure("IN-002", "Formalités d'écrou", "À l'arrivée au pénitencier, l'agent procède à l'inscription du détenu.", {
                    "Vérification de l'identité, retrait de tous les objets, armes et téléphone.",
                    "Inscription de la durée de la peine dans le système pénitentiaire.",
                    "Remise de la tenue de détenu."
                }),
                Procedure("IN-003", "Exécution de la peine", "La peine commence dès l'inscription au pénitencier et se poursuit jusqu'à son terme.", {
                    "Une déconnexion n'interrompt pas la peine : le temps restant est repris à la reconnexion.",
                    "Évasion : AUT-009. Aide fournie à un détenu pour s'évader : AUT-011, ou AUT-012 avec une arme."
                }),
                Procedure("IN-004", "Comportement en détention", "Les infractions commises en détention (violences, trafic, menaces) sont sanctionnées par les agents pénitentiaires selon le Code pénal.", {
                    "La nouvelle peine s'ajoute au temps restant."
                }),
                Procedure("IN-005", "Libération", "À la fin de la peine, le détenu est libéré à la sortie du pénitencier.", {
                    "Ses effets personnels non saisis lui sont rendus.",
                    "Les avis de recherche liés aux faits sanctionnés sont levés."
                }),
                Procedure("IN-006", "Cellule de dégrisement", "Une personne en état d'ivresse manifeste peut être placée en cellule de dégrisement pour sa sécurité, pour une durée maximale de 10 minutes.", {
                    "Ce placement n'est pas une peine de prison."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_preuves",
            title = "Preuves, rapports et casier",
            icon = "fas fa-folder-open",
            description = "Collecte des preuves, rédaction des rapports et tenue du casier judiciaire.",
            articles = {
                Procedure("PR-001", "Modes de preuve", "Les faits peuvent être établis par tout moyen loyal.", {
                    "Constatation directe par un agent.",
                    "Enregistrement vidéo (caméra-piéton, caméra de surveillance, dashcam).",
                    "Objets saisis, empreintes, analyses, relevés téléphoniques.",
                    "Aveux de la personne ou témoignages concordants."
                }),
                Procedure("PR-002", "Caméra-piéton", "Les agents sont encouragés à enregistrer leurs interventions.", {
                    "L'enregistrement est obligatoire lors de l'usage d'une arme à feu, d'une poursuite ou d'une perquisition."
                }),
                Procedure("PR-003", "Rapport d'intervention", "Toute sanction de prison, toute saisie et tout usage de la force donnent lieu à un rapport.", {
                    "Le rapport mentionne : identité de la personne, date, lieu, faits, articles retenus, peine, saisies, agents présents.",
                    "Il est rédigé avant la fin du service de l'agent."
                }),
                Procedure("PR-004", "Casier judiciaire", "Chaque sanction de délit ou de crime est inscrite au casier judiciaire de la personne.", {
                    "Les contraventions ne sont pas inscrites, sauf les infractions routières entraînant un retrait de points.",
                    "Le casier est consulté pour déterminer la récidive (PE-005) et la première infraction (PE-004)."
                }),
                Procedure("PR-005", "Chaîne de conservation des preuves", "Les preuves saisies sont placées sous scellés et déposées au casier des preuves.", {
                    "Seul un agent habilité peut retirer une preuve du casier, et cela doit être consigné."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_particulieres",
            title = "Situations particulières",
            icon = "fas fa-triangle-exclamation",
            description = "Prises d'otages, personnes blessées, agents publics, braquages et événements majeurs.",
            articles = {
                Procedure("SI-001", "Prise d'otage et négociation", "En cas de prise d'otage, la priorité absolue est la vie des otages.", {
                    "Un négociateur est désigné ; seul lui communique avec les preneurs d'otage.",
                    "Les demandes des preneurs d'otage peuvent être acceptées si elles ne mettent pas d'autres vies en danger (ex. : laisser fuir un véhicule).",
                    "L'assaut est décidé par le chef de l'unité d'intervention (BRI), après accord du Procureur, sauf danger immédiat pour la vie d'un otage.",
                    "Sans unité d'intervention sur place, les agents sécurisent le périmètre, maintiennent le contact et attendent la BRI : ils ne donnent pas l'assaut, sauf danger immédiat."
                }),
                Procedure("SI-002", "Braquage en cours", "Lors d'un braquage, les agents établissent un périmètre de sécurité avant toute intervention.", {
                    "Le nombre d'unités engagées doit rester raisonnable et proportionné au nombre de suspects.",
                    "Les civils sont évacués du périmètre."
                }),
                Procedure("SI-003", "Suspect blessé ou inconscient", "Un suspect blessé ou inconscient doit être soigné avant toute sanction.", {
                    "Les agents l'escortent jusqu'à l'hôpital et restent à ses côtés pendant les soins.",
                    "La garde à vue commence uniquement lorsque le médecin l'autorise."
                }),
                Procedure("SI-004", "Infraction commise par un agent public", "Un agent des forces de l'ordre qui commet une infraction est sanctionné comme tout citoyen.", {
                    "La procédure est ouverte par un OPJ d'un autre service, ou à défaut d'une qualification supérieure à celle de l'agent mis en cause ; le Procureur fixe la peine.",
                    "Les faits sont signalés à la hiérarchie de son service (direction de la Police Nationale ou de la Police Municipale) pour d'éventuelles sanctions disciplinaires."
                }),
                Procedure("SI-005", "Élus et personnalités", "Le gouverneur, les maires et les élus ne bénéficient d'aucune immunité pénale.", {
                    "Leur interpellation doit être signalée immédiatement à la direction de la Police Nationale."
                }),
                Procedure("SI-006", "Coopération entre services", "La Police Nationale et la Police Municipale se prêtent assistance mutuelle.", {
                    "La direction de l'intervention est attribuée selon l'article FO-008.",
                    "Un agent d'un service peut sanctionner une infraction constatée lors d'une intervention de l'autre service.",
                    "Les ambulanciers ne sanctionnent pas mais peuvent témoigner des faits."
                }),
                Procedure("SI-007", "Événements majeurs", "Lors d'une émeute, d'un attentat ou d'une catastrophe, la direction de la Police Nationale peut déclarer un état d'urgence temporaire, en lien avec la Police Municipale.", {
                    "Couvre-feu, zones interdites et contrôles renforcés peuvent alors être mis en place.",
                    "L'état d'urgence est annoncé publiquement et ne peut excéder la durée de la session de jeu."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_recours",
            title = "Contestation et recours",
            icon = "fas fa-comments",
            description = "Voies de contestation d'une sanction en l'absence de tribunal.",
            articles = {
                Procedure("RE-001", "Recours", "Toute personne sanctionnée peut contester la peine.", {
                    "Amende forfaitaire d'un agent : recours auprès d'un OPJ, sur place ou dans les 24 heures.",
                    "Décision du Procureur : recours auprès du staff, dans les 24 heures.",
                    "La sanction peut être confirmée, réduite ou annulée ; elle ne peut jamais être aggravée.",
                    "Le recours ne suspend pas l'incarcération."
                }),
                Procedure("RE-002", "Annulation et remboursement", "Lorsqu'une sanction est annulée, l'amende est remboursée et la mention est retirée du casier.", {
                    "Le temps de prison déjà effectué ne peut pas être compensé."
                }),
                Procedure("RE-003", "Plainte contre un agent", "Toute personne peut déposer une plainte contre un agent pour abus, violences ou corruption.", {
                    "La plainte est traitée par la hiérarchie du service concerné (Police Nationale ou Police Municipale).",
                    "Le plaignant ne peut subir aucune représaille."
                }),
                Procedure("RE-004", "Dépôt de plainte", "Toute victime peut déposer plainte au commissariat ou auprès d'un agent en service.", {
                    "La plainte est enregistrée et peut donner lieu à une enquête ou à un avis de recherche."
                })
            }
        },
        -- ====================================================================
        {
            id = "proc_deontologie",
            title = "Déontologie des forces de l'ordre",
            icon = "fas fa-shield-halved",
            description = "Obligations des agents chargés d'appliquer la loi.",
            articles = {
                Procedure("DE-001", "Exemplarité", "L'agent est tenu à un comportement exemplaire, en service comme hors service.", {
                    "Il respecte lui-même le Code pénal et le Code de la route, sauf nécessité d'intervention.",
                    "Il reste courtois et vouvoie les personnes contrôlées."
                }),
                Procedure("DE-002", "Impartialité", "L'agent applique la loi de la même façon à tous, sans considération de relation personnelle, d'appartenance ou d'origine.", {
                    "Un agent ne peut pas sanctionner un membre de sa famille ou un proche ; il passe le relais à un collègue."
                }),
                Procedure("DE-003", "Probité", "L'agent ne doit jamais accepter d'argent, de cadeaux ou de faveurs en lien avec ses fonctions.", {
                    "Toute tentative de corruption doit être signalée et sanctionnée (AUT-002 pour celui qui propose, AUT-003 pour l'agent qui sollicite ou accepte)."
                }),
                Procedure("DE-004", "Identification", "L'agent en service doit pouvoir être identifié.", {
                    "Il porte l'uniforme de son service et son matricule, sauf mission en civil autorisée par un OPJ.",
                    "Il doit donner son service, son matricule et sa qualification à toute personne qui le demande."
                }),
                Procedure("DE-005", "Secret professionnel", "L'agent ne divulgue pas les informations obtenues en service (enquêtes, fichiers, fréquences).", {
                    "Toute fuite est sanctionnée par l'article ADM-010."
                }),
                Procedure("DE-006", "Obligation d'intervenir", "Un agent témoin d'une infraction grave doit intervenir ou demander des renforts, même hors service."),
                Procedure("DE-007", "Devoir de signaler", "Un agent témoin d'un abus commis par un collègue doit le signaler à sa hiérarchie.")
            }
        }
    }
}
