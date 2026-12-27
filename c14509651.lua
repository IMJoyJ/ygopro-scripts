--カース・ネクロフィア
-- 效果：
-- 这张卡不能通常召唤，用卡的效果才能特殊召唤。这个卡名的①②的效果1回合各能使用1次。
-- ①：以除外的3只自己的恶魔族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽回到卡组。
-- ②：怪兽区域的这张卡被对方破坏送去墓地的回合的结束阶段发动。这张卡从墓地特殊召唤。那之后，可以选最多有自己场上的魔法·陷阱卡的卡名种类数量的对方场上的卡破坏。
function c14509651.initial_effect(c)
	-- 这张卡不能通常召唤，用卡的效果才能特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(c14509651.splimit)
	c:RegisterEffect(e0)
	-- 这个卡名的①的效果1回合只能使用1次。①：以除外的3只自己的恶魔族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(14509651,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,14509651)
	e1:SetTarget(c14509651.sptg1)
	e1:SetOperation(c14509651.spop1)
	c:RegisterEffect(e1)
	-- 记录这张卡从自己怪兽区域被对方破坏送去墓地的状态的持续辅助效果（供②效果在结束阶段检测）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetOperation(c14509651.tgop)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：怪兽区域的这张卡被对方破坏送去墓地的回合的结束阶段发动。这张卡从墓地特殊召唤。那之后，可以选最多有自己场上的魔法·陷阱卡的卡名种类数量的对方场上的卡破坏。（注意：e3 漏设 SetCategory）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(14509651,1))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,14509652)
	e3:SetCondition(c14509651.spcon2)
	e3:SetTarget(c14509651.sptg2)
	e3:SetOperation(c14509651.spop2)
	c:RegisterEffect(e3)
end
-- 特殊召唤条件判定：仅允许由带有 EFFECT_TYPE_ACTIONS 标志的卡的效果特殊召唤
function c14509651.splimit(e,se,sp,st)
	return se:IsHasType(EFFECT_TYPE_ACTIONS)
end
-- ①效果对象过滤函数：筛选表侧表示除外且可以返回卡组的恶魔族怪兽
function c14509651.spcfilter(c)
	return c:IsRace(RACE_FIEND) and c:IsFaceup() and c:IsAbleToDeck()
end
-- ①效果的对象校验与目标检查函数：校验对象为己方除外区符合条件的卡，并检查自身可特召、怪兽区有空位且己方除外区有至少3只恶魔族怪兽
function c14509651.sptg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and c14509651.spcfilter(chkc) end
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 判断自己怪兽区域是否存在可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 判断自己除外区是否存在至少3只表侧表示且可返回卡组的恶魔族怪兽
		and Duel.IsExistingTarget(c14509651.spcfilter,tp,LOCATION_REMOVED,0,3,nil) end
	-- 提示自己选择要返回卡组的恶魔族怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己除外区选择3只表侧表示的恶魔族怪兽作为对象
	local g=Duel.SelectTarget(tp,c14509651.spcfilter,tp,LOCATION_REMOVED,0,3,3,nil)
	-- 登记操作信息：预计将选中的3只对象怪兽返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,3,0,0)
	-- 登记操作信息：预计将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的结算处理函数：先将这张卡从手卡特殊召唤，成功后再将仍与效果关联的对象怪兽洗回卡组
function c14509651.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 尝试将这张卡从手卡以表侧表示特殊召唤到自己怪兽区域，并确认是否特召成功
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 从连锁对象卡片组中筛选仍与当前效果关联的卡
		local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
		-- 将选中的对象恶魔族怪兽返回持有者卡组并洗切
		Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- 送墓记录函数：若这张卡是从自己怪兽区域被对方以破坏原因送去墓地，则给自身注册持续到回合结束的标记 14509651
function c14509651.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and rp==1-tp and bit.band(r,REASON_DESTROY)~=0 then
		c:RegisterFlagEffect(14509651,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
-- ②效果发动条件函数：检查自身是否带有本回合从自己怪兽区被对方破坏送墓的标记 14509651
function c14509651.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(14509651)>0
end
-- ②效果目标函数：必发效果始终返回 true，并登记将自身特殊召唤的操作信息（注意：效果 e3 漏设 SetCategory）
function c14509651.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 【真实脚本缺陷/YGO316】此处顶层无条件声明了 CATEGORY_SPECIAL_SUMMON 操作信息，但效果 e3 完全省略了 e3:SetCategory(...)（未包含 CATEGORY_SPECIAL_SUMMON 及 CATEGORY_DESTROY），可能导致依赖效果分类的判定/AI 检测异常
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②效果结算函数：若自身仍与效果关联且成功从墓地特殊召唤，统计自己场上面朝上的魔法·陷阱卡卡名种类数，询问玩家是否选最多该数量的对方场上卡破坏
function c14509651.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与本效果关联并将其从墓地以表侧表示特殊召唤到自己怪兽区域
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取自己魔法与陷阱区域所有表侧表示的卡（用于统计卡名种类数）
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_SZONE,0,nil)
		local ct=g:GetClassCount(Card.GetCode)
		-- 获取对方场上全部的卡作为可破坏候选
		local dg=Duel.GetMatchingGroup(nil,tp,0,LOCATION_ONFIELD,nil)
		-- 若己方表侧魔陷卡名种类数与对方场上卡数均大于0，则询问自己是否执行破坏处理
		if ct>0 and #dg>0 and Duel.SelectYesNo(tp,aux.Stringid(14509651,2)) then  --"是否选对方的卡破坏？"
			-- 中断当前效果，使之后的破坏处理与特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 提示自己选择要破坏的对方场上的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local sg=dg:Select(tp,1,ct,nil)
			-- 对选中的对方场上卡进行不取对象的选择提示
			Duel.HintSelection(sg)
			-- 【真实脚本缺陷/YGO402】破坏选中的对方场上的卡，但效果 e3 未调用 SetCategory 设置 CATEGORY_DESTROY（应为 CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY）；虽然破坏为“那之后，可以……”的选发处理且数量不确定故不强制写入 SetOperationInfo，但效果分类仍应声明 CATEGORY_DESTROY
			Duel.Destroy(sg,REASON_EFFECT)
		end
	end
end
