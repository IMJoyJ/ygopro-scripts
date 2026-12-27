--リンク・デコーダー
-- 效果：
-- 4星以下的电子界族怪兽1只
-- 这个卡名的效果1回合只能使用1次。
-- ①：作为原本攻击力是2300以上的电子界族连接怪兽的连接素材让这张卡被送去墓地的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
local s,id,o=GetID()
-- 初始化卡片效果：添加连接怪兽苏生限制与连接召唤手续，并注册作为指定电子界族连接怪兽素材送去墓地时的自我苏生效果e1。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置连接召唤手续：使用1只满足 s.mfilter 条件的怪兽作为连接素材（4星以下的电子界族怪兽1只）。
	aux.AddLinkProcedure(c,s.mfilter,1,1)
	-- ①：作为原本攻击力是2300以上的电子界族连接怪兽的连接素材让这张卡被送去墓地的场合才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BE_MATERIAL)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
end
-- 定义连接召唤的素材过滤函数：要求素材怪兽为4星以下且为电子界族。
function s.mfilter(c)
	-- 【确认脚本缺陷 YGO318 / Warning】检查素材怪兽是否为4星以下且为电子界族。缺陷原因：连接召唤手续素材过滤使用了通用接口 c:IsRace(RACE_CYBERSE)，而非连接素材专用接口 c:IsLinkRace(RACE_CYBERSE)。实战影响：根据 ocgcore/card.cpp 的 get_link_race 实现，只有 IsLinkRace 才会考虑 EFFECT_ADD_LINK_RACE 等“作为连接素材时追加种族”的效果，通用 IsRace 会漏判此类怪兽。正确思路：改用 c:IsLinkRace(RACE_CYBERSE)。
	return c:IsLevelBelow(4) and c:IsRace(RACE_CYBERSE)
end
-- 定义①效果的发动条件函数：确认这张卡当前位于墓地、因连接召唤（r==REASON_LINK）被送墓，且作为素材召唤的怪兽为电子界族且原本攻击力在2300以上。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=c:GetReasonCard()
	return c:IsLocation(LOCATION_GRAVE) and r==REASON_LINK
		and rc:IsRace(RACE_CYBERSE) and rc:GetBaseAttack()>=2300
end
-- 定义①效果的发动处理（Target）函数：检查自己怪兽区域有空位且这张卡可以被特殊召唤，并登记特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 在发动前检查（chk==0）时，确认自己怪兽区域至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁的特殊召唤操作信息：将要特殊召唤这张卡 c（1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义①效果的效果处理（Operation）函数：若这张卡仍与效果关联则特殊召唤自身，成功后赋予离场时除外的效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与本效果关联（未在连锁中离开墓地），并尝试将其以表侧表示特殊召唤到自己场上。
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
