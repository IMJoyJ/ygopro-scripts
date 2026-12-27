--エルシャドール・シェキナーガ
-- 效果：
-- 「影依」怪兽＋地属性怪兽
-- 这张卡用融合召唤才能从额外卡组特殊召唤。这个卡名的①的效果1回合只能使用1次。
-- ①：特殊召唤的怪兽的效果发动时才能发动。那个发动无效并破坏。那之后，从自己手卡选1张「影依」卡送去墓地。
-- ②：这张卡被送去墓地的场合，以自己墓地1张「影依」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
function c74822425.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加影依融合怪兽专用的融合召唤手续：「影依」怪兽＋地属性怪兽。
	aux.AddFusionProcShaddoll(c,ATTRIBUTE_EARTH)
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	e2:SetRange(LOCATION_EXTRA)
	e2:SetValue(c74822425.splimit)
	c:RegisterEffect(e2)
	-- 这个卡名的①的效果1回合只能使用1次。①：特殊召唤的怪兽的效果发动时才能发动。那个发动无效并破坏。那之后，从自己手卡选1张「影依」卡送去墓地。【脚本缺陷】e3:SetCategory只写了CATEGORY_NEGATE+CATEGORY_DESTROY，漏写了CATEGORY_TOGRAVE，见ID 19。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(74822425,0))  --"无效并破坏"
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,74822425)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetCode(EVENT_CHAINING)
	e3:SetCondition(c74822425.discon)
	e3:SetTarget(c74822425.distg)
	e3:SetOperation(c74822425.disop)
	c:RegisterEffect(e3)
	-- ②：这张卡被送去墓地的场合，以自己墓地1张「影依」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(74822425,1))  --"加入手卡"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e4:SetTarget(c74822425.thtg)
	e4:SetOperation(c74822425.thop)
	c:RegisterEffect(e4)
end
-- 特殊召唤条件判断：仅允许通过融合召唤方式从额外卡组特殊召唤。
function c74822425.splimit(e,se,sp,st)
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
-- ①效果的发动条件：自身未处于战破确定状态，连锁效果是在怪兽区发动的特殊召唤怪兽的效果，且该连锁的发动可被无效。
function c74822425.discon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	-- 获取触发本连锁的卡片发动时所在的位置。
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return loc==LOCATION_MZONE and re:IsActiveType(TYPE_MONSTER)
		and re:GetHandler():IsSummonType(SUMMON_TYPE_SPECIAL)
		-- 检查该连锁的发动是否可以被无效。
		and Duel.IsChainNegatable(ev)
end
-- 过滤函数：检查卡片是否属于「影依」字段。
function c74822425.filter(c)
	return c:IsSetCard(0x9d)
end
-- ①效果的发动检测与操作信息设置：检查自己手卡是否有「影依」卡，声明无效操作信息并在目标可被破坏时声明破坏操作信息。
function c74822425.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张「影依」卡（作为后续必须送墓的处理前提）。
	if chk==0 then return Duel.IsExistingMatchingCard(c74822425.filter,tp,LOCATION_HAND,0,1,nil) end
	-- 声明本效果处理涉及使触发连锁的发动无效的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 声明本效果处理涉及破坏触发连锁的卡片的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ①效果的处理函数：无效该发动并尝试破坏那张卡；若破坏成功则中断处理并从自己手卡选1张「影依」卡送去墓地。【脚本缺陷】e3缺少CATEGORY_TOGRAVE分类，见ID 19。
function c74822425.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行无效发动，并依次判断触发卡是否仍与原效果保持联系以及破坏处理是否成功破坏了至少1张卡。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(eg,REASON_EFFECT)>0 then
		-- 提示玩家选择要送去墓地的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 从自己手卡选择1张「影依」卡。
		local g=Duel.SelectMatchingCard(tp,c74822425.filter,tp,LOCATION_HAND,0,1,1,nil)
		if g:GetCount()>0 then
			-- 中断效果处理，使之后的送去墓地与前面的无效并破坏视为不同时处理。
			Duel.BreakEffect()
			-- 【真实脚本缺陷/YGO402】将所选「影依」卡以效果方式送去墓地。本操作属于e3同一效果处理中的必发后续动作（且distg已强制检查手卡有「影依」卡才能发动），但e3:SetCategory仅设置了CATEGORY_NEGATE+CATEGORY_DESTROY，漏写了CATEGORY_TOGRAVE。这会导致依赖CATEGORY_TOGRAVE检测效果分类的卡片无法正确识别本效果。正确思路：在e3:SetCategory中补充CATEGORY_TOGRAVE。
			Duel.SendtoGrave(g,REASON_EFFECT)
		end
	end
end
-- 回收目标过滤函数：自己墓地的「影依」魔法·陷阱卡，且可以加入手卡。
function c74822425.thfilter(c)
	return c:IsSetCard(0x9d) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果的对象选择与检测：检查并从自己墓地选择1张「影依」魔法·陷阱卡作为对象，声明加入手卡的操作信息。
function c74822425.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c74822425.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1张满足条件的「影依」魔法·陷阱卡可成为对象。
	if chk==0 then return Duel.IsExistingTarget(c74822425.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示玩家选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张满足条件的「影依」魔法·陷阱卡作为对象。
	local g=Duel.SelectTarget(tp,c74822425.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 声明本效果处理涉及将所选1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果的处理函数：若对象卡仍与本效果保持联系，则将其加入自己手卡。
function c74822425.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡加入自己手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
