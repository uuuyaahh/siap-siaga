class OfficerProfile {
  final String unitType; // 'medical', 'fire', 'police', 'disaster'
  final String unitCode; // e.g. 'POS-DK-01', 'POLSEK-01'
  final String unitName; // e.g. 'Pos Damkar Sektor Kota'
  final String officerName;
  final String officerId; // NRP / NIP
  final String tacticalRole; // 'Komandan Regu', 'Pengemudi Armada', 'Petugas Lapangan'
  bool isOnline;

  String get badgeNumber => officerId;

  OfficerProfile({
    required this.unitType,
    required this.unitCode,
    required this.unitName,
    required this.officerName,
    required this.officerId,
    required this.tacticalRole,
    this.isOnline = true,
  });

  String get typeLabel {
    switch (unitType) {
      case 'medical':
        return 'Ambulans & Medis Gawat Darurat';
      case 'fire':
        return 'Pemadam Kebakaran & Penyelamatan';
      case 'police':
        return 'Patroli Sabhara / Lantas Presisi';
      case 'disaster':
        return 'Tim TRC BPBD & Evakuasi Bencana';
      default:
        return 'Unit Reaksi Cepat';
    }
  }
}
