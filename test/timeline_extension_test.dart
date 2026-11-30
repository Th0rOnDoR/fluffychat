// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/utils/matrix_sdk_extensions/timeline_extension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';

import 'utils/test_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('getEventByIdWithLatestEdit shows the latest edit while the plain '
      'room event stays original', () async {
    final client = await prepareTestClient();
    // The fake homeserver exposes exactly one joined room with timeline
    // messages.
    final room = client.getRoomById('!726s6s6q:example.com')!;
    final timeline = await room.getTimeline();

    final pinned = timeline.events.firstWhere(
      (event) =>
          event.type == EventTypes.Message &&
          event.relationshipType == null &&
          event.body.isNotEmpty,
    );

    Event editEvent(String body, int ageMs) => Event.fromJson({
      'event_id': '\$edit$ageMs:fakeServer.notExisting',
      'room_id': room.id,
      'sender': pinned.senderId,
      'origin_server_ts': DateTime.now().millisecondsSinceEpoch - ageMs,
      'type': EventTypes.Message,
      'content': {
        'body': body,
        'm.new_content': {'body': body},
        'm.relates_to': {
          'rel_type': RelationshipTypes.edit,
          'event_id': pinned.eventId,
        },
      },
    }, room);

    timeline.addAggregatedEvent(editEvent('Edited by another client!', 0));
    timeline.addAggregatedEvent(editEvent('An older edit!', 60 * 1000));

    expect(
      (await timeline.getEventByIdWithLatestEdit(pinned.eventId))?.body,
      'Edited by another client!',
    );
    expect((await room.getEventById(pinned.eventId))?.body, pinned.body);
  });
}
