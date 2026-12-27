--D・コンバートユニット
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己场上1只机械族怪兽为对象才能发动。那只怪兽的表示形式的以下效果适用。
-- ●攻击表示：和作为对象的怪兽卡名不同的1只「变形斗士」怪兽从卡组特殊召唤。那之后，作为对象的怪兽回到持有者卡组最上面。
-- ●守备表示：作为对象的怪兽变成攻击表示，从手卡把1只4星以下的机械族怪兽特殊召唤。
local s,id,o=GetID()
-- 注册卡片的初始化效果：创建自由时点发动的通常魔法效果e1，设置取对象、誓约1回合1次限制及target/activate函数。
function s.initial_effect(c)
	-- ①：以自己场上1只机械族怪兽为对象才能发动。那只怪兽的表示形式的以下效果适用。●攻击表示：和作为对象的怪兽卡名不同的1只「变形斗士」怪兽从卡组特殊召唤。那之后，作为对象的怪兽回到持有者卡组最上面。●守备表示：作为对象的怪兽变成攻击表示，从手卡把1只4星以下的机械族怪兽特殊召唤。（真实缺陷[YGO402]：e1的SetCategory漏标了CATEGORY_TODECK，同时也漏标了守备分支的CATEGORY_POSITION，与s.target的SetOperationInfo及s.activate中的SendtoDeck/ChangePosition不一致）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义①效果的对象过滤函数：筛选表侧表示的机械族怪兽，攻击表示时需可回卡组且卡组有异名「变形斗士」怪兽可特召，守备表示时需手卡有4星以下机械族怪兽可特召。
function s.tgfilter(c,e,tp)
	if not (c:IsFaceup() and c:IsRace(RACE_MACHINE)) then return false end
	if c:IsAttackPos() then
		return c:IsAbleToDeck()
			-- 检查自己卡组是否存在可特殊召唤且与对象怪兽卡名不同的「变形斗士」怪兽。
			and Duel.IsExistingMatchingCard(s.atkspfilter,tp,LOCATION_DECK,0,1,nil,e,tp,c:GetCode())
	else
		-- 检查自己手卡是否存在可特殊召唤的4星以下机械族怪兽。
		return Duel.IsExistingMatchingCard(s.defspfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
	end
end
-- 定义攻击表示分支的卡组特召过滤函数：筛选卡名不同且可被特殊召唤的「变形斗士」怪兽。
function s.atkspfilter(c,e,tp,code)
	return c:IsSetCard(0x26) and not c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义守备表示分支的手卡特召过滤函数：筛选等级4以下且可被特殊召唤的机械族怪兽。
function s.defspfilter(c,e,tp)
	return c:IsRace(RACE_MACHINE) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义①效果的目标函数开头及取对象再检查分支，确保对象仍在自己怪兽区、表侧机械族且表示形式类别未改变。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp)
		and chkc:IsFaceup() and chkc:IsRace(RACE_MACHINE) and chkc:IsPosition(e:GetLabel()) end
	-- 检查发动条件：自己场上是否存在至少1个可用的怪兽区域。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查发动条件：自己场上是否存在至少1只满足tgfilter条件的表侧机械族怪兽。
		and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向自己发出选择提示，要求选择作为效果对象的自己场上怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从自己场上选择1只满足条件的机械族怪兽作为①效果的对象。
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	e:SetLabel(tc:GetPosition()|POS_FACEUP)
	if tc:IsAttackPos() then
		-- 设置攻击表示分支的操作信息：将对象怪兽返回卡组。
		Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
		-- 设置攻击表示分支的操作信息：从自己卡组特殊召唤1只怪兽。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	else
		-- 设置守备表示分支的操作信息：改变对象怪兽的表示形式。
		Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
		-- 设置守备表示分支的操作信息：从自己手卡特殊召唤1只怪兽。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	end
end
-- 定义①效果的结算操作函数：确认对象仍与效果有联系后，按对象当前的攻击/守备表示分别执行对应的特殊召唤与回卡组或转攻处理。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	if tc:IsAttackPos() and tc:IsFaceup()
		-- 确认自己怪兽区仍有至少1个空格可供从卡组特殊召唤。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向自己发出选择提示，要求选择要从卡组特殊召唤的「变形斗士」怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组选择1只与对象卡名不同且可特召的「变形斗士」怪兽。
		local g=Duel.SelectMatchingCard(tp,s.atkspfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,tc:GetCode())
		if g:GetCount()>0 then
			-- 将选中的「变形斗士」怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
			-- 洗切自己的卡组。
			Duel.ShuffleDeck(tp)
			-- 中断当前效果，使特殊召唤与随后将对象回卡组顶端视为不同时处理。
			Duel.BreakEffect()
			-- 将对象怪兽以效果原因回到持有者卡组最上面。（真实缺陷[YGO402]：此处调用了Duel.SendtoDeck且s.target声明了CATEGORY_TODECK，但e1:SetCategory仅含SPECIAL_SUMMON+DECKDES+DECK_SPSUMMON，漏标了CATEGORY_TODECK，会导致依赖Effect.GetCategory检测回卡组分类的效果或AI漏判；应在e1:SetCategory中补充CATEGORY_TODECK）
			Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
	-- 守备表示分支：将与效果有联系的守备表示对象怪兽变为表侧攻击表示并确认转换成功。
	elseif tc:IsDefensePos() and Duel.ChangePosition(tc,POS_FACEUP_ATTACK)~=0
		-- 确认自己怪兽区仍有至少1个空格可供从手卡特殊召唤。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向自己发出选择提示，要求选择要从手卡特殊召唤的4星以下机械族怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己手卡选择1只4星以下机械族怪兽。
		local g2=Duel.SelectMatchingCard(tp,s.defspfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
		if g2:GetCount()>0 then
			-- 将选中的手卡机械族怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g2,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
