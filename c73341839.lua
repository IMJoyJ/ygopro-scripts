--ショートヴァレル・ドラゴン
-- 效果：
-- 「弹丸」怪兽2只
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡在墓地存在，自己场上有「枪管」连接怪兽存在的场合，把自己场上1只连接3以下的怪兽解放才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡不能作为连接标记数量和解放的怪兽相同的怪兽的连接素材。
function c73341839.initial_effect(c)
	c:EnableReviveLimit()
	-- 连接召唤手续：「弹丸」怪兽（字段0x102）2只。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0x102),2,2)
	-- 这个卡名的效果1回合只能使用1次。①：这张卡在墓地存在，自己场上有「枪管」连接怪兽存在的场合，把自己场上1只连接3以下的怪兽解放才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(73341839,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,73341839)
	e1:SetCondition(c73341839.spcon)
	e1:SetCost(c73341839.spcost)
	e1:SetTarget(c73341839.sptg)
	e1:SetOperation(c73341839.spop)
	c:RegisterEffect(e1)
end
-- 过滤条件：自己场上表侧表示的「枪管」（字段0x10f）连接怪兽。
function c73341839.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x10f) and c:IsType(TYPE_LINK)
end
-- ①效果的发动条件：检查自己场上是否存在「枪管」连接怪兽。
function c73341839.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在至少1只满足条件的「枪管」连接怪兽。
	return Duel.IsExistingMatchingCard(c73341839.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 解放代价过滤条件：连接标记数量为3以下的怪兽，且解放该怪兽后自己怪兽区有空位可用于特殊召唤此卡。
function c73341839.costfilter(c,tp)
	-- 同时校验连接标记为3以下（c:IsLinkBelow(3)）与解放后有可用怪兽区（Duel.GetMZoneCount(tp,c)>0）。
	return c:IsLinkBelow(3) and Duel.GetMZoneCount(tp,c)>0
end
-- ①效果的发动代价：选择并解放1只连接3以下的怪兽，并记录其连接标记数量。
function c73341839.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1只可解放且满足条件的怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,c73341839.costfilter,1,nil,tp) end
	-- 让玩家从自己场上选择1只连接3以下的怪兽作为解放代价。
	local sg=Duel.SelectReleaseGroup(tp,c73341839.costfilter,1,1,nil,tp)
	e:SetLabel(sg:GetFirst():GetLink())
	-- 将所选怪兽以发动代价原因（REASON_COST）解放。
	Duel.Release(sg,REASON_COST)
end
-- ①效果的目标检查与操作信息设置：确认自身能被特殊召唤并登记从墓地特召自身的操作信息。
function c73341839.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计从墓地特殊召唤这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若自身仍与效果相关联且成功特殊召唤，则附加不能作为特定连接怪兽素材的限制。
function c73341839.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否与效果相关联，并将其以表侧表示特殊召唤到自己场上。
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个效果特殊召唤的这张卡不能作为连接标记数量和解放的怪兽相同的怪兽的连接素材。【真实缺陷/YGO333】：此处误用SetTarget(c73341839.lklimit)而非SetValue(c73341839.lklimit)，导致引擎查询EFFECT_CANNOT_BE_LINK_MATERIAL时默认返回0而使该限制完全失效。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 设置永续效果码为不能作为连接素材（EFFECT_CANNOT_BE_LINK_MATERIAL）。【真实缺陷/YGO333】：经核查D:\Git\ygopro\ocgcore\card.cpp(is_can_be_link_material)源码，引擎仅评估eset[i]->get_value(scard)而完全不检查SetTarget；本脚本仅调用SetTarget(c73341839.lklimit)未调用SetValue，导致get_value恒为0（false），此限制完全失效（仍可作为同连接值怪兽的连接素材），必须将SetTarget改为SetValue。
		e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetTarget(c73341839.lklimit)
		e1:SetLabel(e:GetLabel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
-- 连接素材限制回调函数：当目标连接怪兽的连接标记数量等于e:GetLabel()（解放的怪兽的连接标记数量）时返回true以禁止作为其素材（因第47行误用SetTarget而非SetValue，此函数实际不会被引擎调用）。
function c73341839.lklimit(e,c)
	if not c then return false end
	local lk=e:GetLabel()
	return c:IsLink(lk)
end
