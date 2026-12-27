--R.B.ラムダキャノン
-- 效果：
-- 这张卡召唤·特殊召唤的场合：可以以「奏悦机组 λ羔羊炮」以外的自己墓地1只「奏悦机组」怪兽为对象；那只怪兽加入手卡。
-- 这张卡在「奏悦机组」连接怪兽所连接区存在的场合：可以支付1200基本分；这张卡破坏，把对方的手卡确认，那之后可以把其中1只怪兽在对方场上效果无效特殊召唤。
-- 「奏悦机组 λ羔羊炮」的每个效果1回合各能使用1次。
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤/特殊召唤成功时回收墓地「反叛曲机器人」怪兽的①效果（e1及克隆的e2），以及连接状态时支付1200基本分自爆看对方手卡并可特召怪兽的②效果（e3）
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合，以「反叛曲机器人拉牧达加农炮」以外的自己墓地1只「反叛曲机器人」怪兽为对象才能发动。那只怪兽加入手卡。这个卡名的①的效果1回合只能使用1次。（注意：目标函数s.thtg存在真实的YGO304缺陷，漏写chkc参数与对象转移校验，详见第36行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索效果"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡是和「反叛曲机器人」连接怪兽连接状态的场合，支付1200基本分才能发动。这张卡破坏，把对方手卡全部确认。那之后，可以选那之内的1只怪兽在对方场上特殊召唤。这个效果特殊召唤的怪兽的效果无效化。这个卡名的②的效果1回合只能使用1次。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果的回收过滤器：筛选卡号不是本卡（排除「反叛曲机器人拉牧达加农炮」）、属于「反叛曲机器人」（0x1cf）字段、是怪兽且能加入手卡的卡
function s.thfilter(c)
	return not c:IsCode(id) and c:IsSetCard(0x1cf) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果的目标函数：检查并选择自己墓地1只满足条件的「反叛曲机器人」怪兽作为对象，登记加入手卡的操作信息。【真实缺陷 YGO304】：e1/e2均设置了EFFECT_FLAG_CARD_TARGET，但s.thtg漏写了第10个参数chkc以及if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.thfilter(chkc) end校验；当对方连锁暗迁士等转移对象效果时，引擎传入chkc进行合法性校验会被完全忽略，只要自己墓地存在任意满足s.thfilter的卡就会误判任意候选卡为合法对象，导致不合法卡（如非「反叛曲机器人」、同名卡或对方墓地的卡）可能被错误加入手卡。正确写法应加上chkc参数并在函数开头补齐if chkc then校验
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只满足s.thfilter条件的「反叛曲机器人」怪兽作为发动对象
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示自己选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在墓地中选择1只满足s.thfilter条件的怪兽并设为当前连锁对象
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记当前连锁的加入手卡操作信息（对象为g，数量1，位置tp墓地）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,LOCATION_GRAVE)
end
-- ①效果的处理函数：确认对象卡仍与当前连锁相关联且不受王家长眠之谷影响时，将其加入手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象卡
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡是否仍与本连锁相关联且通过王家长眠之谷的墓地操作检测
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 以效果原因将目标怪兽加入其持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- ②效果的辅助过滤器：筛选场上表侧表示的「反叛曲机器人」（0x1cf）连接怪兽
function s.ecfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1cf) and c:IsType(TYPE_LINK)
end
-- ②效果的发动条件函数：收集双方场上所有表侧「反叛曲机器人」连接怪兽所连接区的卡片，判断其中是否包含本卡
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区所有表侧表示的「反叛曲机器人」连接怪兽
	local lg=Duel.GetMatchingGroup(s.ecfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	local lg2=Group.CreateGroup()
	-- 遍历这些连接怪兽并合并它们各自的连接区卡片组
	for lc in aux.Next(lg) do
		lg2:Merge(lc:GetLinkedGroup())
	end
	return lg2 and lg2:IsContains(e:GetHandler())
end
-- ②效果的发动代价函数：检查并支付1200基本分
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否能支付1200基本分
	if chk==0 then return Duel.CheckLPCost(tp,1200) end
	-- 支付1200基本分作为发动代价
	Duel.PayLPCost(tp,1200)
end
-- ②效果的目标函数：检查对方手卡中是否存在至少1张非公开卡，并登记破坏本卡的操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡是否存在至少1张非公开的卡片
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NOT(Card.IsPublic),tp,0,LOCATION_HAND,1,nil) end
	-- 登记破坏本卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
-- ②效果的特召过滤器：筛选能由自己以表侧表示特殊召唤到对方场上的怪兽
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
end
-- ②效果的处理函数：先破坏本卡，再确认对方全部手卡，可选其中1只怪兽在对方场上特殊召唤并使其效果无效化，最后洗切对方手卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若本卡不再与连锁关联或未能成功破坏，则中止后续处理
	if not c:IsRelateToChain() or Duel.Destroy(c,REASON_EFFECT)==0 then return end
	-- 获取对方全部手卡
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if g:GetCount()>0 then
		-- 向自己展示（确认）对方全部手卡
		Duel.ConfirmCards(tp,g)
		if g:IsExists(s.spfilter,1,nil,e,tp)
			-- 检查对方怪兽区是否仍有可用的空格
			and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
			-- 询问自己是否要从确认的手卡中选择1只怪兽特殊召唤到对方场上
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否特殊召唤？"
			-- 提示自己选择要特殊召唤的怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:FilterSelect(tp,s.spfilter,1,1,nil,e,tp)
			local tc=sg:GetFirst()
			-- 尝试将所选怪兽以表侧表示特殊召唤到对方场上（分步特召以便附加无效效果）
			if Duel.SpecialSummonStep(tc,0,tp,1-tp,false,false,POS_FACEUP) then
				-- 这个效果特殊召唤的怪兽的效果无效化（注册EFFECT_DISABLE）
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1)
				-- 这个效果特殊召唤的怪兽的效果无效化（注册EFFECT_DISABLE_EFFECT）
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e2)
			end
			-- 完成分步特殊召唤的收尾处理
			Duel.SpecialSummonComplete()
		end
		-- 洗切对方手卡
		Duel.ShuffleHand(1-tp)
	end
end
