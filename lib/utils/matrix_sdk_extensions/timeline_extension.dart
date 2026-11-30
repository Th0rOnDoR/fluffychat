// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';

extension LatestEditExtension on Timeline {
  Future<Event?> getEventByIdWithLatestEdit(String eventId) async {
    final event = await getEventById(eventId);
    if (event == null) {
      return null;
    }
    return event.getDisplayEvent(this);
  }
}
