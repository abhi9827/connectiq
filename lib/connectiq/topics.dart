enum Group {
  outdoors('Travel & outdoors'),
  music('Music'),
  food('Food & drink'),
  arts('Arts & culture'),
  sports('Sports & fitness'),
  tech('Technology'),
  hobbies('Hobbies');

  const Group(this.label);
  final String label;
}

// Names are stable wire identifiers for version 1 cards.
enum Topic {
  hiking(
    Group.outdoors,
    'Hiking',
    'hike hikes hiking trek treks trekking backpacking',
  ),
  camping(Group.outdoors, 'Camping', 'camping campsites campsite campfire'),
  travel(
    Group.outdoors,
    'Travel',
    'travel traveling travelling travels wanderlust roadtrip vacation',
  ),
  beaches(
    Group.outdoors,
    'Beaches',
    'beach beaches seaside snorkeling surfing',
  ),
  wildlife(Group.outdoors, 'Wildlife', 'wildlife birdwatching birding safari'),
  climbing(Group.outdoors, 'Climbing', 'climbing bouldering rockclimbing'),
  jazz(Group.music, 'Jazz', 'jazz'),
  rock(Group.music, 'Rock music', 'rockmusic punkrock altrock indieRock'),
  pop(Group.music, 'Pop music', 'popmusic kpop synthpop'),
  concerts(
    Group.music,
    'Live music',
    'concert concerts livemusic gigs musicfestival',
  ),
  guitar(Group.music, 'Guitar', 'guitar guitars guitarist acousticguitar'),
  piano(Group.music, 'Piano', 'piano pianist'),
  classical(
    Group.music,
    'Classical music',
    'classicalmusic symphony orchestra',
  ),
  hiphop(Group.music, 'Hip-hop', 'hiphop rap rapper'),
  electronic(Group.music, 'Electronic music', 'edm techno electronicmusic'),
  coffee(
    Group.food,
    'Coffee',
    'coffee espresso latte cappuccino coffeelover barista pourover',
  ),
  tea(Group.food, 'Tea', 'tea chai matcha'),
  cooking(Group.food, 'Cooking', 'cooking recipe recipes homemade chef'),
  baking(Group.food, 'Baking', 'baking baker sourdough baked'),
  streetfood(Group.food, 'Street food', 'streetfood momos tacos'),
  dining(Group.food, 'Dining out', 'restaurants restaurant foodie brunch'),
  photography(
    Group.arts,
    'Photography',
    'photography photographer photoshoot photowalk streetphotography',
  ),
  cinema(
    Group.arts,
    'Movies',
    'cinema movie movies film films filmmaking cinephile',
  ),
  reading(
    Group.arts,
    'Reading',
    'reading books book bookworm novels fiction bookclub bookstagram',
  ),
  painting(Group.arts, 'Painting', 'painting watercolor watercolour acrylics'),
  drawing(
    Group.arts,
    'Drawing',
    'drawing illustration sketching sketchbook doodling',
  ),
  dance(Group.arts, 'Dance', 'dance dancing ballet choreography'),
  writing(Group.arts, 'Writing', 'poetry poems poet writing storytelling'),
  museums(Group.arts, 'Museums', 'museum museums artgallery galleries'),
  running(
    Group.sports,
    'Running',
    'running jogging marathon runner trailrunning halfmarathon',
  ),
  cycling(
    Group.sports,
    'Cycling',
    'cycling biking cyclist mountainbiking bicycle',
  ),
  yoga(Group.sports, 'Yoga', 'yoga yogi ashtanga vinyasa'),
  gym(
    Group.sports,
    'Gym',
    'workout gym workouts weightlifting powerlifting fitness',
  ),
  football(Group.sports, 'Football', 'football soccer futsal'),
  cricket(Group.sports, 'Cricket', 'cricket cricketmatch'),
  basketball(Group.sports, 'Basketball', 'basketball nba'),
  swimming(Group.sports, 'Swimming', 'swimming swimmer'),
  tennis(Group.sports, 'Tennis', 'tennis'),
  coding(
    Group.tech,
    'Programming',
    'programming coding kotlin flutter python javascript typescript webdev softwaredevelopment',
  ),
  design(
    Group.tech,
    'Design',
    'ux ui graphicdesign typography figma productdesign',
  ),
  robotics(Group.tech, 'Robotics', 'robotics robots arduino'),
  ai(
    Group.tech,
    'Machine learning',
    'machinelearning deeplearning neuralnetworks',
  ),
  gaming(Group.hobbies, 'Gaming', 'gaming videogames gamer esports'),
  boardgames(Group.hobbies, 'Board games', 'boardgames boardgame tabletop'),
  chess(Group.hobbies, 'Chess', 'chess checkmate'),
  gardening(
    Group.hobbies,
    'Gardening',
    'gardening gardener houseplants succulents',
  ),
  crafts(
    Group.hobbies,
    'Crafts',
    'crafts crochet knitting pottery ceramics embroidery',
  ),
  pets(
    Group.hobbies,
    'Pets',
    'cats dogs puppy puppies kittens kitten pets catlover doglover',
  );

  const Topic(this.group, this.label, this.aliases);
  final Group group;
  final String label;
  final String aliases;
}

class InterestCard {
  InterestCard(Iterable<Topic> items) : topics = Set.unmodifiable(items) {
    if (topics.isEmpty) {
      throw const FormatException('Choose at least one topic.');
    }
  }

  final Set<Topic> topics;

  String encode() =>
      'CIQ1/${Topic.values.where(topics.contains).map((t) => t.name).join(",")}';

  factory InterestCard.decode(String input) {
    const error = FormatException(
      'Paste a complete ConnectIQ card beginning with CIQ1/.',
    );
    if (input.length > 1024) throw error;
    final text = input.trim();
    if (!text.startsWith('CIQ1/')) throw error;
    final topics = <Topic>{};
    final ids = Topic.values.asNameMap();
    for (final key in text.substring(5).split(',')) {
      final topic = ids[key];
      if (topic == null || !topics.add(topic)) throw error;
    }
    return InterestCard(topics);
  }
}

class Overlap {
  Overlap(this.mine, this.theirs);
  final Set<Topic> mine, theirs;
  Set<Topic> get shared => mine.intersection(theirs);
  Set<Topic> get all => mine.union(theirs);
  int get percent => (100 * shared.length / all.length).round();

  Map<Group, Overlap> get groups => {
    for (final group in Group.values)
      if (all.any((t) => t.group == group))
        group: Overlap(
          mine.where((t) => t.group == group).toSet(),
          theirs.where((t) => t.group == group).toSet(),
        ),
  };
}

final example = Overlap(
  {
    Topic.hiking,
    Topic.travel,
    Topic.camping,
    Topic.jazz,
    Topic.concerts,
    Topic.coffee,
    Topic.cooking,
    Topic.photography,
    Topic.reading,
    Topic.yoga,
    Topic.running,
  },
  {
    Topic.hiking,
    Topic.travel,
    Topic.jazz,
    Topic.concerts,
    Topic.coffee,
    Topic.baking,
    Topic.photography,
    Topic.reading,
    Topic.cinema,
    Topic.running,
  },
);
