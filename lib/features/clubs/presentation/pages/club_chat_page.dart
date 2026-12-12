import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/validators/club_validators.dart';
import '../bloc/club_chat/club_chat_bloc.dart';
import '../widgets/club_rows.dart';

/// Chat del club (CLUB-029), en su versión sencilla.
class ClubChatPage extends StatelessWidget {
  const ClubChatPage({super.key, required this.args, this.onToggleTheme});

  final ClubArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ClubChatBloc>()..add(ClubChatStarted(args.clubId)),
    child: BlocBuilder<ClubChatBloc, ClubChatState>(
      builder: (context, state) {
        final s = context.strings;
        return ElsaPageScaffold(
          title: args.name,
          onToggleTheme: onToggleTheme,
          scrollable: false,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: switch (state.status) {
                  _ when state.left && state.entries.isEmpty =>
                    const SizedBox.shrink(),
                  ClubChatStatus.loading => const Center(
                    child: ElsaLoadingElsa(),
                  ),
                  ClubChatStatus.failure => SingleChildScrollView(
                    padding: ElsaPageScaffold.contentPadding,
                    child: ClubState.error(
                      title: s.clubChatError,
                      message: s.clubsErrorBody,
                      actionLabel: s.retry,
                      onAction: () => context.read<ClubChatBloc>().add(
                        ClubChatStarted(args.clubId),
                      ),
                    ),
                  ),
                  ClubChatStatus.ready when state.entries.isEmpty =>
                    SingleChildScrollView(
                      padding: ElsaPageScaffold.contentPadding,
                      child: ClubState.empty(
                        icon: ElsaIcons.chatCircleDots,
                        title: s.clubChatEmpty,
                        message: s.clubChatEmptyBody,
                      ),
                    ),
                  ClubChatStatus.ready => _Thread(entries: state.entries),
                },
              ),
              if (state.left)
                Padding(
                  padding: const EdgeInsets.all(ElsaSpace.space4),
                  child: ElsaNotice(
                    message: s.clubChatLeft,
                    kind: ElsaNoticeKind.info,
                  ),
                )
              else if (state.status == ClubChatStatus.ready)
                const _Composer(),
            ],
          ),
        );
      },
    ),
  );
}

/// De abajo hacia arriba: el último mensaje queda siempre a la vista, aunque
/// se abra el teclado.
class _Thread extends StatelessWidget {
  const _Thread({required this.entries});

  final List<ClubChatEntry> entries;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ClubChatBloc>();
    final myId = bloc.me?.id;
    return Align(
      alignment: Alignment.topCenter,
      child: ListView.separated(
        reverse: true,
        shrinkWrap: true,
        padding: const EdgeInsets.all(ElsaSpace.space4),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: ElsaSpace.space5),
        itemBuilder: (context, i) {
          final e = entries[entries.length - 1 - i];
          final m = e.message;
          final time = s.coachTime(m.sentAt);
          if (m.author.id != myId) {
            return ElsaChatBubble.person(
              key: ValueKey(m.id),
              person: m.author.name,
              text: m.text,
              time: time,
              animateIn: false,
            );
          }
          return Column(
            key: ValueKey(m.id),
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ElsaChatBubble(
                author: ElsaChatAuthor.user,
                text: m.text,
                time: e.status == ClubSendStatus.sending
                    ? s.clubMessageSending
                    : time,
                animateIn: false,
              ),
              if (e.status == ClubSendStatus.failed)
                ElsaListFooter.message(
                  message: s.clubMessageFailed,
                  actionLabel: s.retry,
                  onAction: () => bloc.add(ClubMessageRetried(m.id)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer();

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    context.read<ClubChatBloc>().add(ClubMessageSent(_text.text));
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ValueListenableBuilder(
      valueListenable: _text,
      builder: (context, value, _) {
        final error = ClubValidators.text(value.text);
        return ElsaChatInput(
          controller: _text,
          placeholder: s.clubChatHint,
          errorText: error == ClubFieldError.tooLong
              ? s.tooLong(ClubValidators.maxText)
              : null,
          onSend: error == null ? _send : null,
        );
      },
    );
  }
}
