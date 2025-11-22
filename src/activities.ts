import axios from 'axios';
import { instrumentTemporalActivity } from './temporal-instrumentation';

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
  const { span, end } = instrumentTemporalActivity('fetchPost');
  try {
    const response = await axios.get<Post>(
      `${JSON_PLACEHOLDER_BASE_URL}/posts/${postId}`
    );
    end('success');
    return response.data;
  } catch (error: any) {
    end('error', error);
    throw error;
  }
}

export async function fetchUser(userId: number): Promise<User> {
  const { span, end } = instrumentTemporalActivity('fetchUser');
  try {
    const response = await axios.get<User>(
      `${JSON_PLACEHOLDER_BASE_URL}/users/${userId}`
    );
    end('success');
    return response.data;
  } catch (error: any) {
    end('error', error);
    throw error;
  }
}

export async function fetchComments(postId: number): Promise<Comment[]> {
  const { span, end } = instrumentTemporalActivity('fetchComments');
  try {
    const response = await axios.get<Comment[]>(
      `${JSON_PLACEHOLDER_BASE_URL}/comments?postId=${postId}`
    );
    end('success');
    return response.data;
  } catch (error: any) {
    end('error', error);
    throw error;
  }
}

export async function fetchAlbum(albumId: number): Promise<Album> {
  const { span, end } = instrumentTemporalActivity('fetchAlbum');
  try {
    const response = await axios.get<Album>(
      `${JSON_PLACEHOLDER_BASE_URL}/albums/${albumId}`
    );
    end('success');
    return response.data;
  } catch (error: any) {
    end('error', error);
    throw error;
  }
}

