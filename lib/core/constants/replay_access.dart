/// Patotas com câmeras, identificadas por ID independentemente do nome.
const _replayGroupIds = {
  '3f401edf-d309-4bae-97d8-28eae0da7a8a', // Bratnava FC
  '395f78ee-20ed-4e5d-a7a7-81ab76684946', // Kanelada
};

bool groupHasReplays(String? groupId) =>
    _replayGroupIds.contains(groupId?.trim().toLowerCase());
