--魔剣達士－タルワール・デーモン
-- 效果：
-- ①：自己场上没有怪兽存在的场合，这张卡可以从手卡特殊召唤。
-- ②：场上的这张卡1回合只有1次不会被对方的效果破坏。
-- ③：只要这张卡在怪兽区域存在，双方不能把其他怪兽作为装备魔法卡的效果的对象。
local s,id,o=GetID()
-- 初始化卡片效果：注册①自身手卡特殊召唤规则、②1回合1次不被对方效果破坏、③禁止双方以其他怪兽为装备魔法卡对象三个效果
function s.initial_effect(c)
	-- ①：自己场上没有怪兽存在的场合，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.hspcon)
	c:RegisterEffect(e1)
	-- ②：场上的这张卡1回合只有1次不会被对方的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.indct)
	c:RegisterEffect(e2)
	-- ③：只要这张卡在怪兽区域存在，双方不能把其他怪兽作为装备魔法卡的效果的对象。（TargetRange 0x34覆盖怪兽区+墓地+除外区，符合官方补充裁定涵盖墓地怪兽）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0x34,0x34)
	e3:SetTarget(s.tglimit)
	e3:SetValue(s.tgoval)
	c:RegisterEffect(e3)
end
-- ①效果特殊召唤条件：检查控制者场上没有怪兽且存在可用的怪兽区域空位
function s.hspcon(e,c)
	if c==nil then return true end
	-- 判断这张卡控制者的怪兽区域是否存在0只怪兽
	return Duel.GetFieldGroupCount(c:GetControler(),LOCATION_MZONE,0)==0
		-- 判断这张卡控制者的怪兽区域是否至少有1个可用空位
		and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
-- ②效果抗性值计算：当破坏原因包含REASON_EFFECT且判定为对方操作时返回1（本回合1次不被破坏），否则返回0
function s.indct(e,re,r,rp)
	-- 【防御性警告/YGO104】经查ocgcore/effect.cpp，因e2注册于自身且effect_owner为PLAYER_NONE，e:GetOwnerPlayer()实际返回当前控制者；常规玩家效果破坏（含EFFECT_SELF_DESTROY）中rp为0或1，此时~=与rp==1-e:GetOwnerPlayer()等价。但在rp为PLAYER_NONE（2，如复合REASON_EFFECT+REASON_RULE或脚本显式传入）的边界情况下~=会误判为对方效果而错误生效，建议改为rp==1-e:GetOwnerPlayer()。
	if r&REASON_EFFECT>0 and e:GetOwnerPlayer()~=rp then
		return 1
	else return 0 end
end
-- ③效果目标限制过滤：匹配除自身以外的所有怪兽卡（含怪兽区、墓地与除外区）
function s.tglimit(e,c)
	return c~=e:GetHandler() and c:IsType(TYPE_MONSTER)
end
-- ③效果来源过滤：仅拦截装备魔法卡的效果（判定激活效果类型为魔法且效果卡具有装备类型）
function s.tgoval(e,re,rp)
	return re:IsActiveType(TYPE_SPELL) and re:GetHandler():IsType(TYPE_EQUIP)
end
