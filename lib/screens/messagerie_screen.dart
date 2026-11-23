import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/etat_vide.dart';
import 'conversation_screen.dart';

/// Liste des conversations.
class MessagerieScreen extends StatefulWidget {
  const MessagerieScreen({super.key});

  @override
  State<MessagerieScreen> createState() => _MessagerieScreenState();
}

class _MessagerieScreenState extends State<MessagerieScreen> {
  final TextEditingController _filtre = TextEditingController();

  @override
  void dispose() {
    _filtre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: EtatApp.instance,
      builder: (BuildContext context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final EtatApp etat = EtatApp.instance;
    final String q = _filtre.text.trim().toLowerCase();
    final List<ConversationDemo> conversations = etat.conversations
        .where(
          (ConversationDemo c) =>
              q.isEmpty ||
              '${c.interlocuteur} ${c.annonce} ${c.dernierMessage}'
                  .toLowerCase()
                  .contains(q),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: !etat.connecte
          ? const EtatVide(
              icone: Icons.chat_bubble_outline_rounded,
              titre: 'Pas encore de messages',
              message:
                  'Connectez-vous pour écrire aux annonceurs et suivre vos '
                  'échanges.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: <Widget>[
                TextField(
                  controller: _filtre,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher une conversation',
                    prefixIcon: Icon(Icons.search_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 10),
                if (conversations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: EtatVide(
                      icone: Icons.forum_outlined,
                      titre: 'Aucune conversation',
                      message: 'Écrivez à un annonceur depuis une annonce.',
                    ),
                  ),
                for (final ConversationDemo c in conversations)
                  _ligne(context, c),
              ],
            ),
    );
  }

  Widget _ligne(BuildContext context, ConversationDemo c) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => ouvrir<void>(context, ConversationScreen(conversation: c)),
      child: _contenuLigne(context, c),
    );
  }

  Widget _contenuLigne(BuildContext context, ConversationDemo c) {
    final bool nonLu = c.nonLus > 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.bordure)),
      ),
      child: Row(
        children: <Widget>[
          AvatarUtilisateur(nom: c.interlocuteur, taille: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        c.interlocuteur,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      c.heure,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: nonLu ? FontWeight.w700 : FontWeight.w400,
                        color: nonLu
                            ? AppColors.sarcelle
                            : AppColors.texteEstompe,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  c.annonce,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.sarcelle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        c.dernierMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: nonLu ? AppColors.texte : AppColors.texteDoux,
                          fontWeight: nonLu ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (nonLu) ...<Widget>[
                      const SizedBox(width: 8),
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.sarcelle,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${c.nonLus}',
                          style: const TextStyle(
                            color: AppColors.creme,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
