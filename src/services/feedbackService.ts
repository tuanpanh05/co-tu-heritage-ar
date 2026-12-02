import { FeedbackComment } from '../types/feedback';

const LIKES_STORAGE_KEY = 'cotu_heritage_comment_likes_v4';

export const feedbackService = {
  getLikesMap(): Record<string, boolean> {
    if (typeof window === 'undefined') return {};
    try {
      const raw = localStorage.getItem(LIKES_STORAGE_KEY);
      return raw ? JSON.parse(raw) : {};
    } catch {
      return {};
    }
  },

  applyUserLikes(comment: FeedbackComment): FeedbackComment {
    const userLikes = this.getLikesMap();
    const isLiked = !!userLikes[comment.id];
    return {
      ...comment,
      isLikedByUser: isLiked,
      likes: comment.likes + (isLiked ? 1 : 0)
    };
  },

  toggleLike(commentId: string): boolean {
    try {
      const userLikes = this.getLikesMap();
      const newStatus = !userLikes[commentId];

      if (newStatus) {
        userLikes[commentId] = true;
      } else {
        delete userLikes[commentId];
      }
      localStorage.setItem(LIKES_STORAGE_KEY, JSON.stringify(userLikes));
      window.dispatchEvent(new Event('cotu_feedback_updated'));
      return newStatus;
    } catch (e) {
      console.error('Lỗi khi thả tim bình luận:', e);
      return false;
    }
  }
};
