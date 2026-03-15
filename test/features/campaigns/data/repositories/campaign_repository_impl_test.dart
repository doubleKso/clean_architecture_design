import 'package:flutter_test/flutter_test.dart';
import 'package:nexxus_app/features/campaigns/feature_campaigns.dart';

void main() {
  test('returns local data when remote sync fails', () async {
    final localItems = <CampaignModel>[
      CampaignModel(
        id: 'local-1',
        title: 'Local campaign',
        description: 'Cached item',
        startsAt: DateTime(2026, 1, 1),
        endsAt: DateTime(2026, 1, 31),
      ),
    ];

    final local = _FakeCampaignLocalDataSource(localItems);
    final remote = _FakeCampaignRemoteDataSource(
      items: const <CampaignModel>[],
      shouldThrow: true,
    );

    final repository = CampaignRepositoryImpl(local, remote);

    final result = await repository.getCampaigns();

    expect(result.isSuccess, isTrue);
    expect(
      result.dataOrNull!.map((item) => item.id),
      equals(<String>['local-1']),
    );
  });

  test('syncs from remote when local cache is empty', () async {
    final remoteItems = <CampaignModel>[
      CampaignModel(
        id: 'remote-1',
        title: 'Remote campaign',
        description: 'Fetched from API',
        startsAt: DateTime(2026, 2, 1),
        endsAt: DateTime(2026, 2, 28),
      ),
    ];

    final local = _FakeCampaignLocalDataSource(<CampaignModel>[]);
    final remote = _FakeCampaignRemoteDataSource(items: remoteItems);

    final repository = CampaignRepositoryImpl(local, remote);

    final result = await repository.getCampaigns();

    expect(result.isSuccess, isTrue);
    expect(
      result.dataOrNull!.map((item) => item.id),
      equals(<String>['remote-1']),
    );
  });

  test('returns failure when cache is empty and remote sync fails', () async {
    final local = _FakeCampaignLocalDataSource(<CampaignModel>[]);
    final remote = _FakeCampaignRemoteDataSource(
      items: const <CampaignModel>[],
      shouldThrow: true,
    );

    final repository = CampaignRepositoryImpl(local, remote);

    final result = await repository.getCampaigns();

    expect(result.isFailure, isTrue);
    expect(result.failureOrNull, isNotNull);
  });
}

class _FakeCampaignLocalDataSource implements CampaignLocalDataSource {
  _FakeCampaignLocalDataSource(this._items);

  List<CampaignModel> _items;

  @override
  Future<List<CampaignModel>> getCampaigns() async =>
      List<CampaignModel>.from(_items);

  @override
  Future<void> saveCampaigns(List<CampaignModel> campaigns) async {
    _items = List<CampaignModel>.from(campaigns);
  }

  @override
  Future<void> seedSampleDataIfEmpty() async {}
}

class _FakeCampaignRemoteDataSource implements CampaignRemoteDataSource {
  _FakeCampaignRemoteDataSource({
    required this.items,
    this.shouldThrow = false,
  });

  final List<CampaignModel> items;
  final bool shouldThrow;

  @override
  Future<List<CampaignModel>> getCampaigns() async {
    if (shouldThrow) {
      throw Exception('Remote failure');
    }

    return items;
  }
}
