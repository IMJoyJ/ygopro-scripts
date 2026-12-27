--結晶の魔女サンドリヨン
-- 效果：
-- 属性不同的魔法师族4星怪兽×2
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把这张卡1个超量素材取除才能发动。从卡组把1只「大贤者」怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是「大贤者」怪兽不能从额外卡组特殊召唤。
-- ②：这张卡装备中的场合，以对方场上1只效果怪兽为对象才能发动。那只怪兽的效果直到回合结束时无效。
function c74689476.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加需要2只属性不同的4星魔法师族怪兽作为素材的超量召唤手续。
	aux.AddXyzProcedureLevelFree(c,c74689476.mfilter,c74689476.xyzcheck,2,2)
	-- 属性不同的魔法师族4星怪兽×2；这个卡名的①的效果1回合只能使用1次。①：把这张卡1个超量素材取除才能发动。从卡组把1只「大贤者」怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是「大贤者」怪兽不能从额外卡组特殊召唤。【脚本缺陷】spop第52行早退return会跳过尾部回合自肃注册，见ID 13。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(74689476,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,74689476)
	e1:SetCost(c74689476.spcost)
	e1:SetTarget(c74689476.sptg)
	e1:SetOperation(c74689476.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡装备中的场合，以对方场上1只效果怪兽为对象才能发动。那只怪兽的效果直到回合结束时无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(74689476,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,74689477)
	e2:SetCondition(c74689476.discon)
	e2:SetTarget(c74689476.distg)
	e2:SetOperation(c74689476.disop)
	c:RegisterEffect(e2)
end
-- 过滤可作为超量素材的卡片：怪兽卡、作为超量素材时等级视为4、且种族为魔法师族。
function c74689476.mfilter(c,xyzc)
	return c:IsXyzType(TYPE_MONSTER) and c:IsXyzLevel(xyzc,4) and c:IsRace(RACE_SPELLCASTER)
end
-- 检查所选超量素材卡片组的属性种类数是否等于素材数量（即所有素材属性互不相同）。
function c74689476.xyzcheck(g)
	return g:GetClassCount(Card.GetAttribute)==#g
end
-- ①效果的发动代价：确认自己能从这张卡取除1个超量素材，支付时取除1个超量素材。
function c74689476.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 过滤可特殊召唤的卡片：「大贤者」怪兽，且能被本效果正常特殊召唤。
function c74689476.spfilter(c,e,tp)
	return c:IsSetCard(0x150) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的发动检测：检查自己主要怪兽区是否有空位，且卡组存在满足条件的「大贤者」怪兽。
function c74689476.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区可用空位数量是否大于0。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组是否存在可由本效果特殊召唤的「大贤者」怪兽。
		and Duel.IsExistingMatchingCard(c74689476.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 声明本效果处理涉及从自己卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：若怪兽区有空位则从卡组选1只「大贤者」怪兽特殊召唤，随后注册直到回合结束时只能从额外卡组特召「大贤者」怪兽的限制。【脚本缺陷】第52行若怪兽区无空位直接return，会错误跳过尾部自肃效果的注册（违背OCG规则）。
function c74689476.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实脚本缺陷/YGO356】若处理时自己怪兽区无空位则直接return提前结束函数。由于尾部注册回合自肃（第58-65行）在return之后，会导致前半段未能特召时跳过「这个效果的发动后，直到回合结束时自己不是「大贤者」怪兽不能从额外卡组特殊召唤」的自肃。正确思路：改为用 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then ... end 包裹特召前半段，确保尾部自肃无条件注册。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足条件的「大贤者」怪兽。
	local g=Duel.SelectMatchingCard(tp,c74689476.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if #g>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个效果的发动后，直到回合结束时自己不是「大贤者」怪兽不能从额外卡组特殊召唤。【脚本缺陷】因第52行顶层早退return，怪兽区无空位时该自肃会被错误跳过。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c74689476.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己玩家注册直到回合结束时生效的额外卡组特殊召唤限制效果。【脚本缺陷】位于第52行早退return之后，前半段未能处理时会漏注册此自肃。
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制过滤条件：若待特召的卡位于额外卡组且不属于「大贤者」字段，则禁止特殊召唤。
function c74689476.splimit(e,c)
	return not c:IsSetCard(0x150) and c:IsLocation(LOCATION_EXTRA)
end
-- ②效果的发动条件：检查这张卡当前是否处于装备给怪兽的状态（存在装备对象）。
function c74689476.discon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetEquipTarget()
end
-- ②效果的对象选择与检测：检查对方场上是否存在可作为效果对象且未被无效的表侧表示效果怪兽，选择1只并声明无效化操作信息。
function c74689476.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 验证已选对象是否仍满足条件：对方怪兽区表侧表示、未被无效的效果怪兽。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and aux.NegateEffectMonsterFilter(chkc) end
	-- 检查对方场上是否存在至少1只满足条件的表侧表示效果怪兽可成为对象。
	if chk==0 then return Duel.IsExistingTarget(aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择要无效效果的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 从对方怪兽区选择1只满足条件的效果怪兽作为本效果的对象。
	local g=Duel.SelectTarget(tp,aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 声明本效果处理涉及使所选1只怪兽效果无效的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ②效果的处理函数：若对象怪兽仍在场上表侧表示、与效果保持联系且能被本效果无效，则无效其相关连锁并使其效果直到回合结束时无效。
function c74689476.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsCanBeDisabledByEffect(e) then
		-- 使与该对象怪兽相关的连锁效果无效化（变里侧时重置）。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那只怪兽的效果直到回合结束时无效（赋予EFFECT_DISABLE）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那只怪兽的效果直到回合结束时无效（赋予EFFECT_DISABLE_EFFECT，变里侧时重置）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
