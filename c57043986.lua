--ブルーアイズ・ソリッド・ドラゴン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤成功的场合，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽的效果无效。
-- ②：对方把魔法·陷阱·怪兽的效果发动时才能发动。场上的这张卡回到持有者卡组，从卡组把1只「青眼白龙」特殊召唤。
function c57043986.initial_effect(c)
	-- 登记卡文记载的卡名「青眼白龙」(89631139)，供相关检索与卡名关联判定使用。
	aux.AddCodeList(c,89631139)
	-- ①：这张卡召唤·特殊召唤成功的场合，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽的效果无效。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(57043986,0))
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,57043986)
	e1:SetTarget(c57043986.negtg)
	e1:SetOperation(c57043986.negop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：对方把魔法·陷阱·怪兽的效果发动时才能发动。场上的这张卡回到持有者卡组，从卡组把1只「青眼白龙」特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(57043986,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,57043987)
	e3:SetCondition(c57043986.spcon)
	e3:SetTarget(c57043986.sptg)
	e3:SetOperation(c57043986.spop)
	c:RegisterEffect(e3)
end
-- 过滤函数：判断卡片是否为表侧表示且效果未被无效的怪兽。
function c57043986.negfilter(c)
	-- 检查卡片类型为怪兽，且满足 aux.NegateMonsterFilter（表侧表示、未被无效且属于效果怪兽或原本是效果怪兽）。
	return c:IsType(TYPE_MONSTER) and aux.NegateMonsterFilter(c)
end
-- ①效果的对象校验与选择函数：选择对方场上1只可无效效果的表侧表示怪兽并登记无效操作信息（注：第37行 chkc 校验存在缺陷，详见该行诊断注释）。
function c57043986.negtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】if chkc 校验缺少 chkc:IsControler(1-tp) 单侧控制者限定（且使用了 IsOnField() 而非 IsLocation(LOCATION_MZONE)），与卡文「以对方场上1只表侧表示怪兽为对象」及下方 Duel.IsExistingTarget/SelectTarget 的对方怪兽区限定(0,LOCATION_MZONE)矛盾。若被暗迁士等转移对象效果处理，可能把无效对象转移至自己怪兽（或魔陷区被视为怪兽的卡）。应改为 chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c57043986.negfilter(chkc)。
	if chkc then return chkc:IsOnField() and c57043986.negfilter(chkc) end
	-- 发动前检查对方怪兽区是否存在至少1只满足 negfilter 且可成为本效果对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c57043986.negfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送「请选择要无效的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让自己在对方怪兽区选择1只满足 negfilter 的怪兽并设为当前连锁的对象。
	local g=Duel.SelectTarget(tp,c57043986.negfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记操作信息：本效果将使所选的1只怪兽的效果无效。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ①效果的处理函数：确认对象怪兽仍表侧表示、与本效果关联且可以被效果无效后，无效与其相关的连锁并为该怪兽注册效果无效状态。
function c57043986.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsCanBeDisabledByEffect(e) then
		-- 使对象怪兽当前相关的连锁效果无效化（在里侧表示等重置条件下解除）。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那只怪兽的效果无效。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		tc:RegisterEffect(e2)
	end
end
-- ②效果的发动条件：检查本次连锁发动效果的玩家是否为对方(1-tp)。
function c57043986.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- 过滤函数：判断卡片是否为「青眼白龙」(89631139)且可被本效果特殊召唤。
function c57043986.spfilter(c,e,tp)
	return c:IsCode(89631139) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的对象与发动检查函数：检查本卡离场后自己是否有空怪兽区、本卡能否返回卡组以及卡组是否存在可特殊召唤的「青眼白龙」。
function c57043986.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查若本卡离开怪兽区后自己是否至少有1个可用怪兽区格子，且本卡当前能够返回卡组。
	if chk==0 then return Duel.GetMZoneCount(tp,c)>0 and c:IsAbleToDeck()
		-- 检查自己卡组是否存在至少1只可被特殊召唤的「青眼白龙」。
		and Duel.IsExistingMatchingCard(c57043986.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记操作信息：本效果将从自己卡组特殊召唤1只怪兽（注：此处亦未登记 CATEGORY_TODECK 的 SetOperationInfo，与 e3 漏设 CATEGORY_TODECK 相呼应）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：将仍与效果关联的本卡洗回持有者卡组，若成功且自己怪兽区有空位，则从卡组选择1只「青眼白龙」表侧特殊召唤。
function c57043986.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【脚本缺陷/YGO402】检查本卡是否与效果关联并将其洗回持有者卡组；但发动型效果 e3 的 SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_TODECK（且 sptg 亦未调用 SetOperationInfo 登记 CATEGORY_TODECK）。这会导致检测 CATEGORY_TODECK 的外部效果无法正确识别 e3 为回卡组效果。应在 e3 初始化中补上 +CATEGORY_TODECK 并在 sptg 中补充对应 SetOperationInfo。
	if c:IsRelateToEffect(e) and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
		-- 在自身返回卡组后再次确认自己怪兽区仍有空位，若无空位则中止后续特殊召唤。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 向自己发送「请选择要特殊召唤的卡」的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组选择1只可特殊召唤的「青眼白龙」。
		local g=Duel.SelectMatchingCard(tp,c57043986.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将所选的「青眼白龙」以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
