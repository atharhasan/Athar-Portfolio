import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/open_external_link.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ContactLinksState {
  const ContactLinksState();
}

final class ContactLinksIdle extends ContactLinksState {
  const ContactLinksIdle();

  @override
  bool operator ==(Object other) => other is ContactLinksIdle;

  @override
  int get hashCode => (ContactLinksIdle).hashCode;
}

final class ContactLinksFailed extends ContactLinksState {
  const ContactLinksFailed(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ContactLinksFailed && other.message == message);

  @override
  int get hashCode => Object.hash(ContactLinksFailed, message);
}

/// Opens contact links (mail, dialer, WhatsApp, socials) through a use case,
/// so no widget ever touches `url_launcher` directly.
class ContactLinksCubit extends Cubit<ContactLinksState> {
  ContactLinksCubit({required OpenExternalLink openExternalLink})
      : _openExternalLink = openExternalLink,
        super(const ContactLinksIdle());

  final OpenExternalLink _openExternalLink;

  Future<void> open(String url) async {
    final result = await _openExternalLink(url);
    if (result case Failed<void>(:final failure)) {
      emit(ContactLinksFailed(failure.userMessage));
      emit(const ContactLinksIdle());
    }
  }
}
