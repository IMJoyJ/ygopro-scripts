--No－P.U.N.K.フォクシー・チューン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把自己场上1只「朋克」怪兽解放才能发动。这张卡从手卡特殊召唤。
-- ②：把手卡·场上的这张卡送去墓地才能发动。选自己1张手卡送去墓地，从卡组把1只8星以外的「朋克」怪兽特殊召唤。
-- ③：1回合1次，这张卡战斗破坏对方怪兽时才能发动。自己基本分回复那只怪兽的原本攻击力的数值。
function c55920742.initial_effect(c)
	-- ①：把自己场上1只「朋克」怪兽解放才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(55920742,0))  --"这张卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,55920742)
	e1:SetCost(c55920742.spcost)
	e1:SetTarget(c55920742.sptg)
	e1:SetOperation(c55920742.spop)
	c:RegisterEffect(e1)
	-- ②：把手卡·场上的这张卡送去墓地才能发动。选自己1张手卡送去墓地，从卡组把1只8星以外的「朋克」怪兽特殊召唤。（注：e2的SetCategory漏了CATEGORY_TOGRAVE）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55920742,1))  --"从卡组特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e2:SetCountLimit(1,55920743)
	e2:SetCost(c55920742.spcost1)
	e2:SetTarget(c55920742.sptg1)
	e2:SetOperation(c55920742.spop1)
	c:RegisterEffect(e2)
	-- ③：1回合1次，这张卡战斗破坏对方怪兽时才能发动。自己基本分回复那只怪兽的原本攻击力的数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(55920742,2))
	e3:SetCategory(CATEGORY_RECOVER)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetCountLimit(1)
	-- 使用aux.bdocon检查此卡是否确实战斗破坏了对方怪兽
	e3:SetCondition(aux.bdocon)
	e3:SetTarget(c55920742.rctg)
	e3:SetOperation(c55920742.rcop)
	c:RegisterEffect(e3)
end
-- 过滤可作为cost解放的自己场上「朋克」怪兽（且其离场后自己至少有1个可用怪兽区）
function c55920742.rfilter(c,tp)
	-- 检查目标离场后有可用怪兽格、卡名含「朋克」且为表侧表示或属于tp控制
	return Duel.GetMZoneCount(tp,c)>0 and c:IsSetCard(0x171) and (c:IsFaceup() or c:IsControler(tp))
end
-- ①效果cost：选择并解放自己场上1只符合条件的「朋克」怪兽
function c55920742.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在可解放的「朋克」怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,c55920742.rfilter,1,nil,tp) end
	-- 提示玩家选择要解放的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家从场上选择1只满足条件的「朋克」怪兽
	local g=Duel.SelectReleaseGroup(tp,c55920742.rfilter,1,1,nil,tp)
	-- 作为cost解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- ①效果发动校验：确认此卡自身可特殊召唤并登记特召操作信息
function c55920742.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记从手卡将此卡自身特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：若此卡仍与效果有联系，从手卡表侧表示特殊召唤
function c55920742.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以表侧表示特殊召唤此卡自身到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果cost：检查此卡自身可作为cost送去墓地并将其送去墓地
function c55920742.spcost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将手卡·场上的此卡自身作为cost送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤卡组中8星以外、可特殊召唤的「朋克」怪兽
function c55920742.spfilter(c,e,tp)
	return c:IsSetCard(0x171) and not c:IsLevel(8) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动校验：检查自身离场后有空位、卡组有特召目标且手卡有可送墓的其他卡
function c55920742.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查此卡自身离场后自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler())>0
		-- 检查卡组是否存在8星以外的可特召「朋克」怪兽
		and Duel.IsExistingMatchingCard(c55920742.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
		-- 检查手卡是否存在除此卡自身以外可送去墓地的卡
		and Duel.IsExistingMatchingCard(Card.IsAbleToGrave,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 登记从卡组特殊召唤1只怪兽的操作信息（注：未同时登记CATEGORY_TOGRAVE的操作信息）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理：选自己1张手卡送去墓地，成功后从卡组特殊召唤1只8星以外的「朋克」怪兽
function c55920742.spop1(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要送去墓地的手卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡选择1张可送去墓地的卡
	local tg=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,LOCATION_HAND,0,1,1,nil)
	if tg:GetCount()>0 then
		local tc=tg:GetFirst()
		-- 【脚本缺陷/YGO402】此处以REASON_EFFECT将选中的手卡送去墓地，但发动型效果e2仅设置了SetCategory(CATEGORY_SPECIAL_SUMMON)，漏掉了CATEGORY_TOGRAVE（且sptg1中也未调用SetOperationInfo登记CATEGORY_TOGRAVE）；会导致依赖Effect.IsHasCategory(CATEGORY_TOGRAVE)的相关效果判定遗漏，应改为CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE
		if Duel.SendtoGrave(tg,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_GRAVE) then return end
		-- 确认自己怪兽区仍有空位，否则中断后续特殊召唤
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 提示玩家选择要从卡组特殊召唤的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从卡组选择1只8星以外的「朋克」怪兽
		local g=Duel.SelectMatchingCard(tp,c55920742.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将所选「朋克」怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ③效果对象与信息：获取战斗破坏的对方怪兽原本攻击力并设置回复玩家与数值
function c55920742.rctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	local dam=bc:GetBaseAttack()
	-- 将当前连锁的对象玩家设置为tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为被破坏怪兽的原本攻击力
	Duel.SetTargetParam(dam)
	-- 登记使tp玩家回复dam点基本分的操作信息
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,dam)
end
-- ③效果处理：读取对象玩家与回复数值并回复基本分
function c55920742.rcop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁保存的目标玩家p和回复数值d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 使玩家p以效果回复d点基本分
	Duel.Recover(p,d,REASON_EFFECT)
end
