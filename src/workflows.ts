import { proxyActivities } from '@temporalio/workflow';
import type * as activities from './activities';

const { fetchPost, fetchUser, fetchComments, fetchAlbum } = proxyActivities<typeof activities>({
  startToCloseTimeout: '30s',
  retry: {
    maximumAttempts: 3,
  },
});

export async function jsonPlaceholderWorkflow(
  postId: number = 1,
  albumId: number = 1
): Promise<activities.WorkflowResult> {
  // Fetch post
  const post = await fetchPost(postId);
  
  // Fetch user based on post's userId
  const user = await fetchUser(post.userId);
  
  // Fetch comments for the post
  const comments = await fetchComments(postId);
  
  // Fetch album
  const album = await fetchAlbum(albumId);

  return {
    post,
    user,
    comments,
    album,
  };
}

