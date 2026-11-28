class CampusEvent {
  const CampusEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    required this.type,
    required this.description,
    required this.organizer,
    required this.arrivalNote,
  });

  final String id;
  final String title;
  final String date;
  final String time;
  final String location;
  final String type;
  final String description;
  final String organizer;
  final String arrivalNote;
}

const campusEvents = [
  CampusEvent(
    id: 'muhadera',
    title: 'Muhadera: Adab of Learning',
    date: 'Thu, 22 Oct 2026',
    time: '16:00–17:00',
    location: 'Main Hall',
    type: 'Muhadera',
    description: 'A campus talk on the etiquette of seeking knowledge, respectful participation and putting learning into practice. Open to all students, with a short Q&A at the end.',
    organizer: 'Campus Medresa Student Affairs',
    arrivalNote: 'Arrive by 15:50. Bring your student ID and a notebook. No registration required.',
  ),
  CampusEvent(
    id: 'welcome',
    title: 'New Student Welcome',
    date: 'Fri, 23 Oct 2026',
    time: '10:00–11:30',
    location: 'Auditorium',
    type: 'Welcome Program',
    description: 'Meet fellow students, learn about campus resources, and get an introduction to student life at Campus Medresa.',
    organizer: 'Campus Medresa Student Affairs',
    arrivalNote:
        'Please arrive a few minutes early. All new students are welcome.',
  ),
  CampusEvent(
    id: 'graduation',
    title: 'Farewell & Graduation Ceremony',
    date: 'Sat, 24 Oct 2026',
    time: '14:00–16:00',
    location: 'Main Hall',
    type: 'Ceremony',
    description: 'Join the campus community to celebrate this year’s graduates and wish them well in their next chapter.',
    organizer: 'Campus Medresa Student Affairs',
    arrivalNote: 'Guests should be seated before the ceremony begins.',
  ),
  CampusEvent(
    id: 'library',
    title: 'Campus Library Orientation',
    date: 'Sun, 25 Oct 2026',
    time: '11:00–12:00',
    location: 'Library',
    type: 'Orientation',
    description: 'Get to know the library, its study spaces, and the resources available to students.',
    organizer: 'Campus Library',
    arrivalNote: 'Meet at the library entrance.',
  ),
];
