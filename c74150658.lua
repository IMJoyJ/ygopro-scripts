--タロンズ・オブ・シュリーレン
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：对方回合，以「纹影魔爪」以外的自己场上1只恶魔族·幻想魔族怪兽为对象才能发动。那只怪兽回到手卡，这张卡从手卡特殊召唤。
-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
-- ③：自己的卡为对象的效果由对方发动时，以对方场上1只怪兽为对象才能发动。场上的这张卡回到手卡，那只怪兽破坏。
local s,id,o=GetID()
-- 注册卡片「纹影魔爪」的全部效果：e1为对方回合手卡起动型诱发即时弹回自身以外恶魔/幻想魔族并特召自己的效果；e2为与自身战斗的2只怪兽不会被战斗破坏的永续效果；e3为对方发动以自己卡为对象的效果时弹回自身并破坏对方1只怪兽的诱发即时效果（注意e3漏设了CATEGORY_TOHAND）。
function s.initial_effect(c)
	-- ①：对方回合，以「纹影魔爪」以外的自己场上1只恶魔族·幻想魔族怪兽为对象才能发动。那只怪兽回到手卡，这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(s.indtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：自己的卡为对象的效果由对方发动时，以对方场上1只怪兽为对象才能发动。场上的这张卡回到手卡，那只怪兽破坏。[真实脚本缺陷/YGO402] SetCategory仅设置了CATEGORY_DESTROY，漏写了CATEGORY_TOHAND（尽管destg第84行已设置CATEGORY_TOHAND操作信息且desop确定会执行Duel.SendtoHand）。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_CHAINING)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件函数：检查当前是否为对方回合。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方（1-tp）。
	return Duel.GetTurnPlayer()==1-tp
end
-- 定义①效果的对象过滤函数：需为卡名不是本卡（id）的恶魔族或幻想魔族表侧怪兽、可返回手卡且离开后自己怪兽区仍有空位。
function s.spfilter(c,tp)
	return not c:IsCode(id) and c:IsRace(RACE_FIEND+RACE_ILLUSION) and c:IsFaceup() and c:IsAbleToHand()
		-- 检查该怪兽离开怪兽区后自己场上至少有1个可用的怪兽区格子，以保证本卡能特殊召唤。
		and Duel.GetMZoneCount(tp,c)>0
end
-- 定义①效果的target函数：校验转对象合法性（chkc）以及发动时本卡可特召且自己场上存在符合spfilter的对象怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.spfilter(chkc,tp) end
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 判断自己怪兽区是否存在至少1只满足spfilter且能成为效果对象的怪兽。
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向自己发送选择提示：请选择要返回手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 从自己怪兽区选择1只满足spfilter的怪兽作为对象。
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 设置操作信息：预计将对象怪兽g（1张）返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 设置操作信息：预计将本卡c（1张）特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义①效果的处理函数：若对象怪兽仍与连锁相关且为怪兽，将其返回手卡；若成功回到手卡且本卡仍与连锁相关，则将本卡表侧特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取①效果发动时指定的第1个对象卡tc。
	local tc=Duel.GetFirstTarget()
	-- 确认tc仍与本次连锁相关且为怪兽，并尝试以效果原因将其返回持有者手卡。
	if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0
		and tc:IsLocation(LOCATION_HAND) and c:IsRelateToChain() then
		-- 将本卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的作用范围判定函数：当卡片c是本卡自身，或是正在与本卡进行战斗的怪兽时返回true，使其不会被那次战斗破坏。
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
-- 定义③效果的发动条件函数：对方（rp==1-tp）发动了取对象效果，且其连锁对象中包含自己控制者（tp）的卡。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取正在连锁的效果（ev）所指定的所有对象卡组。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return rp==1-tp and tg and tg:IsExists(Card.IsControler,1,nil,tp)
end
-- 定义③效果的target函数：校验转对象合法性、发动条件、选择对方怪兽区1只怪兽作为对象并设置破坏与回手操作信息（第79行chkc校验存在真实脚本缺陷）。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- [真实脚本缺陷/YGO328] chkc校验分支误用了本卡c:IsLocation(LOCATION_MZONE)而非候选目标chkc:IsLocation(LOCATION_MZONE)；当本卡在怪兽区时，暗迁士等转移对象效果可将对象非法转至对方魔法·陷阱区的卡，与卡文「对方场上1只怪兽」及同函数第80/82行LOCATION_MZONE限定不符。应改为chkc:IsLocation(LOCATION_MZONE)并移除多余的chkc:IsOnField()。
	if chkc then return chkc:IsOnField() and c:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	-- 发动前检查：确认本卡可返回手卡，且对方怪兽区存在至少1只可成为对象的卡。
	if chk==0 then return c:IsAbleToHand() and Duel.IsExistingTarget(nil,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择提示：请选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从对方怪兽区选择1只卡作为破坏对象。
	local g=Duel.SelectTarget(tp,nil,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计破坏对象卡g（1张）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置操作信息：预计将本卡c（1张）返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end
-- 定义③效果的处理函数：若本卡仍与效果相关，先将其返回手卡；若成功回到手卡且对象卡仍与效果相关并为怪兽，则将其破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取③效果发动时指定的第1个对象卡tc。
	local tc=Duel.GetFirstTarget()
	-- [真实脚本缺陷/YGO402] 本行确实以效果原因将本卡返回手卡（确定执行），但e3注册时的SetCategory（第32行）仅含CATEGORY_DESTROY而漏写了CATEGORY_TOHAND，会导致依赖IsHasCategory(CATEGORY_TOHAND)的效果判定或AI检测漏判。应补为CATEGORY_DESTROY+CATEGORY_TOHAND。
	if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)~=0
		and c:IsLocation(LOCATION_HAND) then
		if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) then
			-- 以效果原因破坏对象怪兽tc。
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end
