import axios from 'axios';

const JSON_PLACEHOLDER_BASE_URL = 'https://jsonplaceholder.typicode.com';

export interface Post {
  userId: number;
  id: number;
  title: string;
  body: string;
}

export interface User {
  id: number;
  name: string;
  username: string;
  email: string;
  phone: string;
  website: string;
}

export interface Comment {
  postId: number;
  id: number;
  name: string;
  email: string;
  body: string;
}

export interface Album {
  userId: number;
  id: number;
  title: string;
}

export interface WorkflowResult {
  post: Post;
  user: User;
  comments: Comment[];
  album: Album;
}

export async function fetchPost(postId: number): Promise<Post> {
  const response = await axios.get<Post>(
    `${JSON_PLACEHOLDER_BASE_URL}/posts/${postId}`
  );
  return response.data;
}

export async function fetchUser(userId: number): Promise<User> {
  const response = await axios.get<User>(
    `${JSON_PLACEHOLDER_BASE_URL}/users/${userId}`
  );
  return response.data;
}

export async function fetchComments(postId: number): Promise<Comment[]> {
  const response = await axios.get<Comment[]>(
    `${JSON_PLACEHOLDER_BASE_URL}/comments?postId=${postId}`
  );
  return response.data;
}

export async function fetchAlbum(albumId: number): Promise<Album> {
  const response = await axios.get<Album>(
    `${JSON_PLACEHOLDER_BASE_URL}/albums/${albumId}`
  );
  return response.data;
}

