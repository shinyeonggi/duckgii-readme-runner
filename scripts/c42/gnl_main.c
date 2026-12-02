#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include "get_next_line.h"

/* 파일을 주지 않으면 표준 입력을, 여러 개 주면 한 줄씩 번갈아 읽는다 */
int	main(int ac, char **av)
{
	int		fd[16];
	int		done[16];
	int		count;
	int		left;
	int		i;
	char	*line;

	count = ac - 1;
	if (count == 0)
		fd[0] = 0;
	i = 0;
	while (i < count && i < 16)
	{
		fd[i] = open(av[i + 1], O_RDONLY);
		i++;
	}
	if (count == 0)
		count = 1;
	i = 0;
	while (i < count)
		done[i++] = 0;
	left = count;
	while (left > 0)
	{
		i = 0;
		while (i < count)
		{
			if (!done[i])
			{
				line = get_next_line(fd[i]);
				if (line == NULL)
				{
					printf("[fd %d] NULL (끝)\n", fd[i]);
					done[i] = 1;
					left--;
				}
				else
				{
					printf("[fd %d] %s", fd[i], line);
					if (line[0] == '\0' || line[strlen(line) - 1] != '\n')
						printf("  (개행 없이 끝난 줄)\n");
					free(line);
				}
			}
			i++;
		}
	}
	return (0);
}
