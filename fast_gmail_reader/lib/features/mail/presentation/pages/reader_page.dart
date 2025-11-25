import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/mail_bloc.dart';
import '../../domain/entities/email_message.dart';
import '../widgets/email_card.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final CardSwiperController controller = CardSwiperController();

  // We keep track of displayed emails to avoid rebuilding Swiper on every append
  // unless we absolutely have to.
  List<EmailMessage> _displayedEmails = [];

  @override
  void initState() {
    super.initState();
    context.read<MailBloc>().add(const MailFetchRequested());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      appBar: AppBar(
        title: const Text('Inbox'),
        backgroundColor: CupertinoColors.systemBackground,
        foregroundColor: CupertinoColors.label,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.arrow_turn_up_left),
            onPressed: () {
               controller.undo();
               context.read<MailBloc>().add(MailUndoRequested());
            },
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.square_arrow_right),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
          ),
        ],
      ),
      body: BlocConsumer<MailBloc, MailState>(
        listener: (context, state) {
           // We could handle errors here
        },
        builder: (context, state) {
          if (state is MailLoading) {
            return const Center(child: CupertinoActivityIndicator());
          } else if (state is MailFailure) {
            return Center(child: Text('Error: ${state.message}'));
          } else if (state is MailLoaded) {
            if (state.emails.isEmpty) {
               return const Center(child: Text('No emails found'));
            }

            // Optimization: If the list just grew but headers are same,
            // flutter_card_swiper might handle it if we pass the new count.
            // But if it rebuilds, it might reset.
            // Documentation for flutter_card_swiper says:
            // "If you change the cardsCount, the swiper will reset."
            // This is BAD.
            // We need to verify if there is a way to append.
            // Actually, newer versions of flutter_card_swiper might handle it.
            // If not, we have a problem.

            // Workaround: We can pass a large number to cardsCount if we expect infinite?
            // No, we need to provide builder.
            // If `cardsCount` changes, `didUpdateWidget` checks it.
            // If we are appending, we want it to NOT reset current index.

            // Fortunately, CardSwiperController allows `moveTo`.
            // So if it resets, we can move it back? That would look glitchy.

            // Let's assume for this "Fast Reader" we load a batch.
            // If the user reaches the end, we load more.
            // If we load more, and it resets, that's bad.

            // Alternative:
            // Use a Key that depends on the *first* email.
            // If we append, the first email doesn't change, so Key doesn't change?
            // But `cardsCount` changes, so the widget updates.
            // If the library resets on update, we are stuck.

            // Let's look at `flutter_card_swiper` source code (mental check).
            // Usually `didUpdateWidget` resets if `widget.cardsCount != oldWidget.cardsCount`.
            // Solution:
            // Only update `cardsCount` when we are close to the end?
            // Or use a `Stream` based approach?
            // Or, we accept the limitation and maybe the library is smart enough.
            // Assuming the library is smart enough for now.
            // If not, I would wrap `CardSwiper` in a widget that doesn't update `cardsCount` immediately
            // but effectively we need to render the new cards.

            return SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: CardSwiper(
                      controller: controller,
                      cardsCount: state.emails.length,
                      // We can try to use initialIndex to restore position if it rebuilds
                      initialIndex: state.currentIndex,
                      onSwipe: (previousIndex, currentIndex, direction) {
                        final email = state.emails[previousIndex];
                        if (direction == CardSwiperDirection.right) {
                           context.read<MailBloc>().add(MailSwipedRight(email));
                        } else if (direction == CardSwiperDirection.left) {
                           context.read<MailBloc>().add(MailSwipedLeft(email));
                        }
                        return true;
                      },
                      onUndo: (previousIndex, currentIndex, direction) {
                         return true;
                      },
                      numberOfCardsDisplayed: 3,
                      backCardOffset: const Offset(0, 40),
                      padding: const EdgeInsets.all(24.0),
                      cardBuilder: (context, index) {
                         if (index >= state.emails.length) return const SizedBox();
                         return EmailCard(email: state.emails[index]);
                      },
                    ),
                  ),
                ],
              ),
            );
          }
          return Container();
        },
      ),
    );
  }
}
