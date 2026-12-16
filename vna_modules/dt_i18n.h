#pragma once
#include <stdint.h>
extern uint8_t dt_lang;
const char *dt_tr(const char *s);
// 0x85..0xfb: frequent glyphs; 0xfc/0xfd: remaining glyphs, nonzero second byte.
static inline unsigned dt_zh_index(const char *s){unsigned a=(unsigned char)s[0];if(a>=133&&a<252)return a-133;if(a>=252&&a<=253&&(unsigned char)s[1])return 119+(a-252)*255+(unsigned char)s[1]-1;return 65535u;}
static inline unsigned dt_zh_bytes(const char *s){return (unsigned char)s[0]>=252?2:1;}
