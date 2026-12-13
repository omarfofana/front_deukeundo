import 'package:material_ui/material_ui.dart';

import '../data/donnees_demo.dart';
import '../data/etat_app.dart';
import '../navigation.dart';
import '../theme/app_colors.dart';
import '../widgets/avatar_utilisateur.dart';
import '../widgets/en_tete.dart';
import '../widgets/verre.dart';
import '../widgets/etat_vide.dart';
import 'actions_en_tete.dart';
import 'conversation_screen.dart';
import '../widgets/animations.dart';

/// Onglet Messages : nombre de non-lus, recherche et conversations.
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
    final int nonLus = etat.conversations
        .where((ConversationDemo c) => c.nonLus > 0)
        .length;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: EnTete(actions: actionsEnTete(context)),
      body: ListeVerre(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: <Widget>[
          TitrePage(
            titre: 'Messages',
            trailing: etat.connecte && nonLus > 0
                ? Puce(
                    '$nonLus non lu${nonLus > 1 ? 's' : ''}',
                    style: StylePuce.orange,
                  )
                : null,
          ),
          const SizedBox(height: 20),
          if (!etat.connecte)
            const EtatVide(
              icone: Icons.chat_bubble_outline_rounded,
              titre: 'Pas encore de messages',
              message:
                  'Connecte-toi pour écrire aux annonceurs et aux '
                  'colocs, et suivre tes échanges.',
            )
          else ...<Widget>[
            TextField(
              controller: _filtre,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 16, color: AppColors.texte),
              decoration: const InputDecoration(
                hintText: 'Rechercher un coloc…',
                contentPadding: EdgeInsets.symmetric(vertical: 10),
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 20),
            if (conversations.isEmpty)
              const EtatVide(
                icone: Icons.forum_outlined,
                titre: 'Aucune conversation',
                message:
                    'Écris à un annonceur depuis une annonce, ou à un '
                    'coloc depuis l’onglet Colocs.',
              ),
            for (final (int i, ConversationDemo c)
                in conversations.indexed) ...<Widget>[
              Apparition(
                index: i,
                child: _CarteConversation(conversation: c),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}

/// Une conversation : portrait (point vert si en ligne), nom et heure,
/// annonce ou profil lié, dernier message et pastille des non-lus.
class _CarteConversation extends StatelessWidget {
  const _CarteConversation({required this.conversation});

  final ConversationDemo conversation;

  @override
  Widget build(BuildContext context) {
    final ConversationDemo c = conversation;
    final bool nonLu = c.nonLus > 0;
    return Pression(
      child: Material(
        color: AppColors.surface,
        shape: Carte.forme(rayon: 16),
        child: InkWell(
          customBorder: Carte.contour(rayon: 16),
          onTap: () =>
              ouvrir<void>(context, ConversationScreen(conversation: c)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    AvatarUtilisateur(nom: c.interlocuteur, taille: 48),
                    if (c.enLigne)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Semantics(
                          label: 'En ligne',
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.succes,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.surface,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Lexend',
                                fontSize: 17,
                                height: 24 / 17,
                                fontWeight: FontWeight.w600,
                                color: AppColors.texte,
                              ),
                            ),
                          ),
                          Text(
                            c.heure,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.texteDoux,
                            ),
                          ),
                        ],
                      ),
                      if (c.annonce.isNotEmpty)
                        Text(
                          c.annonce,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: nonLu
                                ? AppColors.bleuNuit
                                : AppColors.texteDoux,
                          ),
                        ),
                      Text(
                        c.dernierMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          color: nonLu ? AppColors.texte : AppColors.texteDoux,
                        ),
                      ),
                    ],
                  ),
                ),
                if (nonLu) ...<Widget>[
                  const SizedBox(width: 12),
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${c.nonLus}',
                      style: const TextStyle(
                        color: AppColors.bleuNuit,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
