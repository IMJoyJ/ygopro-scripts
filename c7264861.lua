--インフェルニティ・ビースト
-- 效果：
-- 自己手卡是0张的场合，得到以下效果。这张卡攻击的场合，对方直到伤害步骤结束时魔法·陷阱卡不能发动。
function c7264861.initial_effect(c)
	-- 【效果】自己手卡是0张的场合，得到以下效果。这张卡攻击的场合，对方直到伤害步骤结束时魔法·陷阱卡不能发动。（注：该永续效果的条件函数存在严重脚本缺陷，见下方 c7264861.condition 注释）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,1)
	e1:SetValue(c7264861.aclimit)
	e1:SetCondition(c7264861.condition)
	c:RegisterEffect(e1)
end
-- 定义永续效果 e1 的条件回调 c7264861.condition：意图判断自己手卡是否为0张且当前攻击怪兽是否为这张卡自身
function c7264861.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷(YGO315)】e1 是 EFFECT_TYPE_FIELD 永续效果，ocgcore(effect.cpp:126) 调用其 condition 时仅传入 1 个参数 (e)，形参 tp 运行时恒为 nil；而 Duel.GetFieldGroupCount(libduel.cpp:2565) 用 lua_tointeger 将 nil 转为 0，导致无论谁操控此卡都错误地检测玩家 0（先攻方）手卡是否为 0 张（后攻方操控时条件判定错乱）；正确写法应改为仅接收 (e) 并使用 e:GetHandlerPlayer() 获取控制者
	return Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)==0 and Duel.GetAttacker()==e:GetHandler()
end
-- 定义发动限制值函数 c7264861.aclimit：当效果 re 属于 EFFECT_TYPE_ACTIVATE（魔法·陷阱卡的发动）时返回 true，禁止对方发动魔法·陷阱卡
function c7264861.aclimit(e,re,tp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
