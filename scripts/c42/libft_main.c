#include <stdio.h>
#include <limits.h>
#include "libft.h"

static void	to_upper(unsigned int i, char *c)
{
	(void)i;
	*c = ft_toupper(*c);
}

static void	no_free(void *content)
{
	(void)content;
}

int	main(void)
{
	char	**words;
	char	*str;
	char	buf[] = "hello libft";
	char	dst[8];
	t_list	*list;
	t_list	*node;
	int		i;

	printf("ft_strlen(\"hello\")           = %zu\n", ft_strlen("hello"));
	printf("ft_atoi(\"   -42abc\")         = %d\n", ft_atoi("   -42abc"));
	printf("ft_isalpha('a'), isdigit('7')  = %d, %d\n", ft_isalpha('a') != 0, ft_isdigit('7') != 0);
	printf("ft_strchr(\"libft\", 'f')    = %s\n", ft_strchr("libft", 'f'));
	printf("ft_strrchr(\"a/b/c\", '/')   = %s\n", ft_strrchr("a/b/c", '/'));
	printf("ft_strnstr(\"42 Seoul\",\"Se\") = %s\n", ft_strnstr("42 Seoul", "Se", 8));
	printf("ft_strncmp(\"abc\",\"abd\",3)  = %d\n", ft_strncmp("abc", "abd", 3) < 0 ? -1 : 1);
	i = (int)ft_strlcpy(dst, "overflow!", sizeof(dst));
	printf("ft_strlcpy(dst[8], \"overflow!\") = %d, dst = %s\n", i, dst);
	ft_memset(dst, '*', 3);
	printf("ft_memset(dst, '*', 3)       = %s\n", dst);
	str = ft_itoa(INT_MIN);
	printf("ft_itoa(INT_MIN)             = %s\n", str);
	free(str);
	str = ft_substr("libft project", 6, 7);
	printf("ft_substr(..., 6, 7)         = %s\n", str);
	free(str);
	str = ft_strjoin("42", "Seoul");
	printf("ft_strjoin(\"42\", \"Seoul\")    = %s\n", str);
	free(str);
	str = ft_strtrim("***hello***", "*");
	printf("ft_strtrim(\"***hello***\")    = %s\n", str);
	free(str);
	ft_striteri(buf, to_upper);
	printf("ft_striteri(toupper)         = %s\n", buf);
	words = ft_split("  split   by  spaces ", ' ');
	i = 0;
	while (words[i])
	{
		printf("ft_split[%d]                  = %s\n", i, words[i]);
		free(words[i]);
		i++;
	}
	free(words);
	list = ft_lstnew("first");
	ft_lstadd_back(&list, ft_lstnew("second"));
	ft_lstadd_front(&list, ft_lstnew("zero"));
	printf("ft_lstsize(list)             = %d\n", ft_lstsize(list));
	node = list;
	while (node)
	{
		printf("  node: %s\n", (char *)node->content);
		node = node->next;
	}
	ft_lstclear(&list, no_free);
	fflush(stdout);
	ft_putendl_fd("ft_putendl_fd: done", 1);
	return (0);
}
