--鍵魔人ハミハミハミング
-- 效果：
-- 3星怪兽×2
-- ①：这张卡特殊召唤成功时，以自己墓地1只「魔人」超量怪兽为对象才能发动。那只怪兽特殊召唤。那之后，可以把最多2张手卡在那只怪兽下面重叠作为超量素材。
-- ②：1回合1次，把这张卡1个超量素材取除，以自己场上1只「魔人」超量怪兽为对象才能发动。这个回合，那只怪兽可以向对方直接攻击。
function c90098780.initial_effect(c)
	-- 为超量怪兽添加召唤手续：使用2只3星怪兽进行超量召唤
	aux.AddXyzProcedure(c,nil,3,2)
	c:EnableReviveLimit()
	-- 对应效果原文：①：这张卡特殊召唤成功时，以自己墓地1只「魔人」超量怪兽为对象才能发动。那只怪兽特殊召唤。那之后，可以把最多2张手卡在那只怪兽下面重叠作为超量素材。（【真实缺陷】本卡官方 FAQ cid=11297 明确记载此效果可在伤害步骤发动，但 e1 缺少 EFFECT_FLAG_DAMAGE_STEP 标志，导致伤害步骤内无法发动）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(90098780,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c90098780.sptg)
	e1:SetOperation(c90098780.spop)
	c:RegisterEffect(e1)
	-- 对应效果原文：②：1回合1次，把这张卡1个超量素材取除，以自己场上1只「魔人」超量怪兽为对象才能发动。这个回合，那只怪兽可以向对方直接攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(90098780,1))  --"直接攻击"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetCost(c90098780.atkcost)
	e2:SetTarget(c90098780.atktg)
	e2:SetOperation(c90098780.atkop)
	-- 【真实缺陷 / YGO400】缺少能否进入战斗阶段及主要阶段1的条件限制：e2 是仅赋予本回合直接攻击能力(EFFECT_DIRECT_ATTACK)的起动效果，按同类效果 OCG 裁定（如「No.82 心园小龙」等）在先攻第1回合、跳过战斗阶段的回合及主要阶段2均不可空发；建议补充 e2:SetCondition(Duel.IsAbleToEnterBP)（或 aux.bpcon；因系起动效果仅限主要阶段，Duel.IsAbleToEnterBP 最精准）
	c:RegisterEffect(e2)
end
-- ①的对象过滤函数：筛选墓地中可被本效果特殊召唤的「魔人」超量怪兽
function c90098780.filter(c,e,tp)
	return c:IsSetCard(0x6d) and c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①的目标函数：检查己方怪兽区有空位且墓地存在满足条件的「魔人」超量怪兽，选择对象并登记特召信息
function c90098780.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c90098780.filter(chkc,e,tp) end
	-- 检查己方主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方墓地是否存在可作为对象的「魔人」超量怪兽
		and Duel.IsExistingTarget(c90098780.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向己方发送“请选择要特殊召唤的卡”的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方选择己方墓地1只「魔人」超量怪兽设为当前连锁对象
	local g=Duel.SelectTarget(tp,c90098780.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记预计特殊召唤对象怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①的效果处理：若对象仍与效果关联则表侧特殊召唤之，成功后可任选最多2张手卡作为该怪兽的超量素材重叠到下面
function c90098780.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象「魔人」超量怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与效果关联并将其表侧特殊召唤到己方场上
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取己方手卡中可成为超量素材的卡片组
		local g=Duel.GetMatchingGroup(Card.IsCanOverlay,tp,LOCATION_HAND,0,nil)
		-- 若手卡存在可叠放的卡，询问己方是否选择手卡叠放到该怪兽下面
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(90098780,2)) then  --"是否要选择手卡在怪兽下面叠放？"
			-- 向己方发送“请选择要作为超量素材的卡”的选择提示
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
			local sg=g:Select(tp,1,2,nil)
			-- 将选中的1～2张手卡重叠到被特召怪兽下方作为超量素材
			Duel.Overlay(tc,sg)
		end
	end
end
-- ②的代价函数：检查并取除这张卡的1个超量素材作为发动代价
function c90098780.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②的对象过滤函数：筛选己方场上表侧表示、且尚未获得直接攻击能力的「魔人」超量怪兽
function c90098780.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x6d) and c:IsType(TYPE_XYZ) and not c:IsHasEffect(EFFECT_DIRECT_ATTACK)
end
-- ②的目标函数：检查并选择己方场上1只满足条件的「魔人」超量怪兽设为效果对象
function c90098780.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c90098780.atkfilter(chkc) end
	-- 检查己方场上是否存在可作为对象的「魔人」超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c90098780.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向己方发送“请选择表侧表示的卡”的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让己方选择己方场上1只表侧表示的「魔人」超量怪兽设为当前连锁对象
	Duel.SelectTarget(tp,c90098780.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②的效果处理：若对象仍与效果关联，则赋予其本回合内可直接向对方攻击的单体效果
function c90098780.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象「魔人」超量怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 对应效果原文：这个回合，那只怪兽可以向对方直接攻击。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
