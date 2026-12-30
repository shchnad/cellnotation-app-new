enum MusicStyle {
  any('any'),
  barocco('barocco'),
  blues('blues'),
  classical('classical'),
  country('country'),
  disco('disco'),
  folk('folk'),
  gregorian('gregorian'),
  hiphop('hip-hop'),
  jazz('jazz'),
  kids('kids'),
  latino('latino'),
  metal('metal'),
  pop('pop'),
  reggae('raggae'),
  rock('rock'),
  soundtrack('soundtrack'),
  techno('techno');

  final String label;
  const MusicStyle(this.label);
}