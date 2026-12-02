#include <stdio.h>
#include <limits.h>
#include "ft_printf.h"

int	main(void)
{
	int		ret1;
	int		ret2;
	int		x;
	char	*null_str;

	x = 42;
	null_str = NULL;
	ret1 = ft_printf("ft_printf | %c %s %d %i %u\n", 'A', "hello", -42, INT_MIN, UINT_MAX);
	ret2 = printf("   printf | %c %s %d %i %u\n", 'A', "hello", -42, INT_MIN, UINT_MAX);
	fflush(stdout);
	printf("return: %d / %d\n\n", ret1, ret2);
	fflush(stdout);
	ret1 = ft_printf("ft_printf | %x %X %p %%\n", 255, 255, &x);
	ret2 = printf("   printf | %x %X %p %%\n", 255, 255, &x);
	fflush(stdout);
	printf("return: %d / %d\n\n", ret1, ret2);
	fflush(stdout);
	ret1 = ft_printf("ft_printf | %d %d %u %x\n", 0, INT_MAX, 0, 0);
	ret2 = printf("   printf | %d %d %u %x\n", 0, INT_MAX, 0, 0);
	fflush(stdout);
	printf("return: %d / %d\n\n", ret1, ret2);
	fflush(stdout);
	ret1 = ft_printf("ft_printf | %s\n", null_str);
	ret2 = printf("   printf | %s\n", null_str);
	fflush(stdout);
	printf("return: %d / %d\n", ret1, ret2);
	return (0);
}
