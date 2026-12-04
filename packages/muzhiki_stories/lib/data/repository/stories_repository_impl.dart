import 'package:dio/dio.dart';
import 'package:muzhiki_stories/data/model/story_model.dart';
import 'package:muzhiki_stories/domain/repository/stories_repository.dart';

class StoriesRepositoryImpl implements StoriesRepository {
  final Dio dio;
  final int placeId;
  final String creativesUrl;
  final bool needStoryType;

  const StoriesRepositoryImpl({
    required this.dio,
    required this.placeId,
    required this.creativesUrl,
    this.needStoryType = true,
  });

  @override
  Future<List<StoryModel>> getStories() async {
    final response = await dio.get(
      creativesUrl,
      queryParameters: {
        'place_id': placeId,
        if (needStoryType) 'type': 'story',
      },
    );

    return StoriesResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    ).data;
  }
}
