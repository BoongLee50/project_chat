package com.moonlighttalk.server.push.mapper;

import com.moonlighttalk.server.push.dto.PushTarget;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface PushTokenMapper {

    /** 같은 폰이 다른 계정으로 쓰던 토큰을 떼어 낸다. */
    void deleteTokenOfOthers(@Param("userId") String userId, @Param("token") String token);

    void upsert(@Param("userId") String userId, @Param("token") String token,
                @Param("platform") String platform, @Param("lang") String lang);

    PushTarget findByUser(@Param("userId") String userId);

    void deleteByUser(@Param("userId") String userId);

    void deleteByToken(@Param("token") String token);
}
