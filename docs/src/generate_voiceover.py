import subprocess
import os
import shutil

AUDIO_DIR = "/Users/macuser/Downloads/FasoSkills1-main/docs/src/voiceover"
if os.path.exists(AUDIO_DIR):
    shutil.rmtree(AUDIO_DIR)
os.makedirs(AUDIO_DIR, exist_ok=True)

# 6 key Acts covering the 44 screenshots smoothly
acts = [
    {
        "id": "act1_intro",
        "title": "Introduction & Authentification Sécurisée",
        "text": "Bienvenue sur FasoSkills, la plateforme moderne de services à domicile du sujet T18. L'application propose une authentification complète par e-mail avec validation JWT, réinitialisation de mot de passe par code OTP sécurisé et sélection instantanée des profils de démonstration.",
        "screens": ["01_connexion.png", "02_inscription_client.png", "03_inscription_artisan.png", "04_mdp_oublie_email.png", "05_mdp_oublie_code.png", "06_email_code_otp_mailpit.png"],
        "badge": "Authentification & Sécurité",
        "badge_class": "badge-auth"
    },
    {
        "id": "act2_client_discovery",
        "title": "Espace Client : Recherche & Publication",
        "text": "Côté client, découvrez un accueil ergonomique et intuitif. Le moteur de recherche multicritère permet de filtrer les artisans par métier et avis certifiés. Le client publie ensuite son besoin en quelques clics avec budget indicatif et photos.",
        "screens": ["07_client_accueil.png", "08_client_recherche_artisans.png", "09_client_profil_artisan.png", "10_client_nouvelle_demande.png", "11_client_demande_publiee.png", "12_client_mes_demandes.png"],
        "badge": "Espace Client",
        "badge_class": "badge-client"
    },
    {
        "id": "act3_artisan_quote",
        "title": "Espace Artisan : Devis en Temps Réel",
        "text": "Du côté des artisans, le tableau de bord affiche les nouvelles opportunités disponibles. L'artisan consulte le détail des besoins et émet un devis chiffré. Le client reçoit l'offre en temps réel grâce à Socket.IO et peut l'accepter immédiatement.",
        "screens": ["22_artisan_accueil.png", "23_artisan_demandes.png", "24_artisan_formulaire_devis.png", "25_artisan_devis_envoye.png", "13_client_devis_recus_temps_reel.png", "14_client_confirmation_acceptation.png"],
        "badge": "Espace Artisan & WebSocket",
        "badge_class": "badge-artisan"
    },
    {
        "id": "act4_execution_chat",
        "title": "Mission Active & Messagerie Instantanée",
        "text": "Une fois le devis validé, la mission passe en statut actif. Clients et artisans communiquent directement grâce à une messagerie instantanée fluide et un centre de notifications en temps réel.",
        "screens": ["15_client_mission_en_cours.png", "16_client_discussions.png", "17_client_messagerie.png", "26_artisan_discussions.png", "27_artisan_messagerie.png", "28_artisan_missions.png"],
        "badge": "Messagerie Instantanée",
        "badge_class": "badge-client"
    },
    {
        "id": "act5_completion_reviews",
        "title": "Fin de Chantier & Évaluations Certifiées",
        "text": "À la fin des travaux, le client évalue la prestation en attribuant des étoiles et un commentaire. Cette note actualise immédiatement la réputation et le profil public de l'artisan pour garantir une entière confiance communautaire.",
        "screens": ["18_client_avis.png", "19_client_avis_publie.png", "20_client_notifications.png", "21_client_profil.png", "29_artisan_profil.png"],
        "badge": "Évaluations & Confiance",
        "badge_class": "badge-artisan"
    },
    {
        "id": "act6_admin_governance",
        "title": "Cockpit Admin, Traçabilité & Sécurité RBAC",
        "text": "L'espace d'administration offre un contrôle total : KPIs d'activité, vérification des artisans avec attribution de badges officiels, modération des avis, journal d'audit infalsifiable et contrôle d'accès strict par rôles avec refus sécurisé.",
        "screens": ["30_admin_tableau_de_bord.png", "31_admin_menu_plus.png", "32_admin_utilisateurs.png", "33_admin_utilisateur_suspendu.png", "34_admin_artisans.png", "35_admin_verification_artisan.png", "36_admin_badge_attribue.png", "37_admin_categories.png", "38_admin_demandes.png", "39_admin_moderation.png", "40_admin_statistiques.png", "41_admin_administrateurs.png", "42_admin_journal_audit.png", "43_admin_parametres_enregistres.png", "44_admin_rbac_moderatrice_refusee.png"],
        "badge": "Administration & Audit",
        "badge_class": "badge-admin"
    }
]

import json

print("Generating French voice files with 'Thomas'...")
manifest = []

for idx, act in enumerate(acts):
    aiff_path = f"{AUDIO_DIR}/{act['id']}.aiff"
    wav_path = f"{AUDIO_DIR}/{act['id']}.wav"
    subprocess.run(["say", "-v", "Thomas", "-r", "165", "-o", aiff_path, act["text"]], check=True)
    subprocess.run(["afconvert", "-f", "WAVE", "-d", "LEI16@44100", aiff_path, wav_path], check=True)
    os.remove(aiff_path)
    
    # Get wav duration using afinfo
    res = subprocess.check_output(["afinfo", wav_path]).decode("utf-8")
    
    import re
    m = re.search(r"estimated duration:\s*([0-9.]+)\s*sec", res)
    dur = float(m.group(1)) if m else 15.0
    print(f"[{idx+1}/{len(acts)}] {act['id']}: duration = {dur:.2f}s")
    
    act_data = dict(act)
    act_data["duration"] = dur
    act_data["wav"] = wav_path
    manifest.append(act_data)

with open(f"{AUDIO_DIR}/manifest.json", "w", encoding="utf-8") as f:
    json.dump(manifest, f, indent=2, ensure_ascii=False)

print("Voice manifest successfully generated!")
