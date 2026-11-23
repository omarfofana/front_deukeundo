import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/format.dart';
import 'detail_annonce_screen.dart';
import 'signalement_screen.dart';

/// Fil de discussion avec un interlocuteur.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, this.conversation});

  /// Conversation affichée ; la première de démonstration par défaut.
  final ConversationDemo? conversation;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _saisie = TextEditingController();
  final ScrollController _defilement = ScrollController();

  ConversationDemo get _conversation =>
      widget.conversation ?? DonneesDemo.conversations.first;
  String get interlocuteur => _conversation.interlocuteur;

  /// Annonce liée à la conversation, retrouvée par son libellé court.
  AnnonceDemo? get _annonce {
    for (final AnnonceDemo a in EtatApp.instance.annonces) {
      if (a.auteur == interlocuteur) return a;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      EtatApp.instance.marquerLu(interlocuteur);
      _allerEnBas();
    });
  }

  @override
  void dispose() {
    _saisie.dispose();
    _defilement.dispose();
    super.dispose();
  }

  void _allerEnBas() {
    if (!_defilement.hasClients) return;
    _defilement.animateTo(
      _defilement.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _envoyer() {
    if (_saisie.text.trim().isEmpty) return;
    EtatApp.instance.envoyerMessage(interlocuteur, _saisie.text);
    _saisie.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => _allerEnBas());
  }

  Future<void> _menu(String choix) async {
    switch (choix) {
      case 'annonce':
        final AnnonceDemo? a = _annonce;
        if (a != null) {
          await ouvrir<void>(context, DetailAnnonceScreen(annonce: a));
        }
      case 'signaler':
        await ouvrir<void>(
          context,
          SignalementScreen(type: 'Utilisateur', cible: interlocuteur),
          plein: true,
        );
      case 'bloquer':
        final bool ok = await confirmer(
          context,
          titre: 'Bloquer $interlocuteur ?',
          message:
              'Vous ne recevrez plus ses messages et la conversation sera '
              'supprimée.',
          action: 'Bloquer',
          dangereux: true,
        );
        if (!ok || !mounted) return;
        EtatApp.instance.bloquer(interlocuteur);
        afficherMessage(context, '$interlocuteur a été bloqué.');
        Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final List<MessageDemo> messages = EtatApp.instance.messagesAvec(
      interlocuteur,
    );
    final AnnonceDemo? annonce = _annonce;
    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            AvatarUtilisateur(nom: interlocuteur, taille: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    interlocuteur,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.texte,
                    ),
                  ),
                  Text(
                    annonce != null ? 'Propriétaire' : 'Membre Deukendo',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: 'Options',
            onSelected: _menu,
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              if (annonce != null)
                const PopupMenuItem<String>(
                  value: 'annonce',
                  child: Text('Voir l’annonce'),
                ),
              const PopupMenuItem<String>(
                value: 'signaler',
                child: Text('Signaler'),
              ),
              const PopupMenuItem<String>(
                value: 'bloquer',
                child: Text('Bloquer'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (annonce != null)
            GestureDetector(
              onTap: () => _menu('annonce'),
              child: _banniereAnnonce(context, annonce),
            ),
          Expanded(
            child: ListView(
              controller: _defilement,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: <Widget>[
                Center(
                  child: Text(
                    'Aujourd’hui',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 14),
                if (messages.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Présentez-vous et posez vos questions sur le logement.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                for (final MessageDemo m in messages) _bulle(context, m),
                const SizedBox(height: 10),
                _avertissement(context),
              ],
            ),
          ),
          _barreSaisie(),
        ],
      ),
    );
  }

  Widget _banniereAnnonce(BuildContext context, AnnonceDemo annonce) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.bordure)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.bleuBrumeVoile,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.apartment_rounded,
              size: 20,
              color: AppColors.texteEstompe,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  annonce.libelleCourt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.texte,
                  ),
                ),
                Text(
                  '${formatFcfa(annonce.coutTotal)} / mois',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.texteEstompe,
          ),
        ],
      ),
    );
  }

  Widget _bulle(BuildContext context, MessageDemo m) {
    return Align(
      alignment: m.deMoi ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: m.deMoi ? AppColors.bleuNuit : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(m.deMoi ? 16 : 4),
            bottomRight: Radius.circular(m.deMoi ? 4 : 16),
          ),
          border: m.deMoi ? null : Border.all(color: AppColors.bordure),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              m.contenu,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: m.deMoi ? AppColors.creme : AppColors.texte,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              m.heure,
              style: TextStyle(
                fontSize: 10,
                color: m.deMoi
                    ? AppColors.creme.withValues(alpha: 0.7)
                    : AppColors.texteEstompe,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avertissement(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.jauneVoile,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.shield_outlined, size: 16, color: AppColors.jaune),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ne versez aucune somme avant la visite. Vous pouvez bloquer ou '
              'signaler cette personne depuis le menu.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _barreSaisie() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.bordure)),
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Joindre',
            onPressed: () => afficherMessage(
              context,
              'L’envoi de photos arrivera avec la version connectée.',
            ),
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.texteEstompe,
            ),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: TextField(
              controller: _saisie,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _envoyer(),
              decoration: const InputDecoration(
                hintText: 'Écrire un message…',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Envoyer',
            child: GestureDetector(
              onTap: _envoyer,
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.bleuNuit,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  size: 19,
                  color: AppColors.creme,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
