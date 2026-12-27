--ボンバー・プレイス
-- 效果：
-- ①：自己·对方回合，可以支付600基本分，从以下选择1个发动（同一连锁上最多1次）。
-- ●自己场上有1～6星的怪兽全部存在的场合才能发动。选对方场上1只表侧表示怪兽，等级·阶级·连接的数值和那个等级相同的除选的怪兽以外的对方场上的怪兽全部破坏。
-- ●选自己场上1只表侧表示怪兽，等级·阶级·连接的数值和那个等级相同的位于选的怪兽的正对面的对方怪兽全部破坏。
local s,id,o=GetID()
-- 初始化炸弹数独家的效果：注册二速的①破坏效果，同一连锁上最多发动1次。
function s.initial_effect(c)
	-- 「①：自己·对方回合，可以支付600基本分，从以下选择1个发动（同一连锁上最多1次）。●自己场上有1～6星的怪兽全部存在的场合才能发动。选对方场上1只表侧表示怪兽，等级·阶级·连接的数值和那个等级相同的除选的怪兽以外的对方场上的怪兽全部破坏。●选自己场上1只表侧表示怪兽，等级·阶级·连接的数值和那个等级相同的位于选的怪兽的正对面的对方怪兽全部破坏。」
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"选对方怪兽"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(s.descost)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
end
-- ①效果的代价处理：检查并支付600基本分。
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否能够支付600基本分。
	if chk==0 then return Duel.CheckLPCost(tp,600) end
	-- 自己支付600基本分。
	Duel.PayLPCost(tp,600)
end
-- 选项1的发动条件检测：检查自己怪兽区表侧表示怪兽是否集齐1～6星的全部等级。
function s.descon1(tp)
	-- 获取自己场上所有表侧表示且等级6以下的怪兽组。
	local g=Duel.GetMatchingGroup(aux.AND(Card.IsFaceup,Card.IsLevelBelow),tp,LOCATION_MZONE,0,nil,6)
	local lvc=0
	-- 遍历自己符合条件的怪兽，用位掩码记录各自等级（bit0～bit5对应1～6星），最终判断lvc==0x3f。
	for tc in aux.Next(g) do
		lvc=lvc|(1<<(tc:GetLevel()-1))
	end
	return lvc==0x3f
end
-- 选项1的基准怪兽过滤函数：对方场上表侧表示有等级怪兽，且对方场上存在至少1只除它以外等级/阶级/连接值等于其等级的表侧表示怪兽。
function s.tgfilter1(c,tp)
	return c:IsFaceup() and c:IsLevelAbove(1)
		-- 检查对方怪兽区除当前基准怪兽c外，是否还存在至少1只等级/阶级/连接值与c等级相同的表侧表示怪兽。
		and Duel.IsExistingMatchingCard(s.desfilter1,tp,0,LOCATION_MZONE,1,c,c:GetLevel())
end
-- 选项1的破坏对象过滤函数：判定对方表侧表示怪兽的等级、阶级或连接值是否等于指定数值lv。
function s.desfilter1(c,lv)
	return c:IsFaceup() and (c:IsLevel(lv) or c:IsRank(lv) or c:IsLink(lv))
end
-- 选项2的基准怪兽过滤函数：自己场上表侧表示有等级怪兽，且同纵列存在至少1只等级/阶级/连接值等于其等级的对方表侧表示怪兽。
function s.tgfilter2(c,tp)
	return c:IsFaceup() and c:IsLevelAbove(1)
		and c:GetColumnGroup():FilterCount(s.desfilter2,nil,tp,c:GetLevel())>0
end
-- 选项2的破坏对象过滤函数：判定是否为同纵列中控制者为对方、表侧表示且等级/阶级/连接值等于lv的怪兽。
function s.desfilter2(c,tp,lv)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsControler(1-tp) and (c:IsLevel(lv) or c:IsRank(lv) or c:IsLink(lv))
end
-- ①效果的目标处理：判定两个选项各自是否可用，让控制者选择其一并记录至label，然后登记破坏操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判定选项1是否满足条件（自己场上有1～6星怪兽且对方场上存在可选基准怪兽）。
	local b1=s.descon1(tp) and Duel.IsExistingMatchingCard(s.tgfilter1,tp,0,LOCATION_MZONE,1,nil,tp)
	-- 判定选项2是否满足条件（自己场上存在可选基准怪兽且正对面纵列有可破坏的对方怪兽）。
	local b2=Duel.IsExistingMatchingCard(s.tgfilter2,tp,LOCATION_MZONE,0,1,nil,tp)
	if chk==0 then return b1 or b2 end
	-- 弹出选项让控制者选择要发动的分支（1为选对方怪兽，2为选自己怪兽）。
	local label=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,0),1},  --"选对方怪兽"
		{b2,aux.Stringid(id,1),2})  --"选自己怪兽"
	e:SetLabel(label)
	-- 获取对方怪兽区所有卡片作为预期操作对象组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 向引擎登记破坏操作信息（CATEGORY_DESTROY），预计至少破坏1只对方怪兽。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①效果的处理函数：按所选分支选定基准怪兽后破坏对应怪兽。（严重缺陷：第66行与第75行Duel.Destroy误传POS_FACEUP,REASON_EFFECT，详见id 25与id 29）
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local label=e:GetLabel()
	if label==1 then
		-- 设置选择提示信息为「请选择」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)  --"请选择"
		-- 从对方怪兽区选择1只满足选项1条件的基准怪兽（不取对象）。
		local g=Duel.SelectMatchingCard(tp,s.tgfilter1,tp,0,LOCATION_MZONE,1,1,nil,tp)
		if g:GetCount()>0 then
			-- 为选定的基准怪兽播放被选中的提示动画。
			Duel.HintSelection(g)
			-- 获取对方怪兽区中除基准怪兽外、等级/阶级/连接值与其等级相同的全部表侧表示怪兽。
			local sg=Duel.GetMatchingGroup(s.desfilter1,tp,0,LOCATION_MZONE,g,g:GetFirst():GetLevel())
			-- 【严重真实缺陷/YGO101】此处误照搬了Duel.Remove的参数顺序。ocgcore/libduel.cpp中Duel.Destroy(targets,reason[,dest=LOCATION_GRAVE])第2参为reason、第3参为dest：POS_FACEUP(0x5)等于REASON_DESTROY|REASON_TEMPORARY，REASON_EFFECT(0x40)等于LOCATION_EXTRA。在ocgcore/operations.cpp:200-225中，dest=0x40虽会回退为LOCATION_GRAVE，但reason会原样记为0x5（丢失REASON_EFFECT且误含REASON_TEMPORARY），会导致所有效果破坏判定/抗性/诱发触发全部出错！应改为Duel.Destroy(sg,REASON_EFFECT)。
			Duel.Destroy(sg,POS_FACEUP,REASON_EFFECT)
		end
	elseif label==2 then
		-- 设置选择提示信息为「请选择」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)  --"请选择"
		-- 从自己怪兽区选择1只满足选项2条件的基准怪兽（不取对象）。
		local g=Duel.SelectMatchingCard(tp,s.tgfilter2,tp,LOCATION_MZONE,0,1,1,nil,tp)
		if g:GetCount()>0 then
			local tc=g:GetFirst()
			-- 为选定的基准怪兽播放被选中的提示动画。
			Duel.HintSelection(g)
			local dg=tc:GetColumnGroup():Filter(s.desfilter2,nil,tp,tc:GetLevel())
			-- 【严重真实缺陷/YGO101】同第66行，误将Duel.Destroy(dg,reason[,dest])写成POS_FACEUP,REASON_EFFECT：第2参POS_FACEUP(0x5=REASON_DESTROY|REASON_TEMPORARY)丢失了REASON_EFFECT且误带REASON_TEMPORARY，第3参REASON_EFFECT(0x40=LOCATION_EXTRA)在operations.cpp中虽回退至LOCATION_GRAVE，但破坏原因字段严重错误，会影响效果破坏抗性与相关触发判定！应改为Duel.Destroy(dg,REASON_EFFECT)。
			Duel.Destroy(dg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
