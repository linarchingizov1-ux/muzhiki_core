import 'package:muzhiki_stories/data/model/story_item_model.dart';

extension StoryItemModelExtension on StoryItemModel {
  String get imageKey => '$storyId|$id|$imageUrl';
}
