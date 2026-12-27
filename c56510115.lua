--ドレミコード・シンフォニア
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己的额外卡组的表侧表示的「七音服」灵摆怪兽种类的以下效果适用。
-- ●3种类以上：这个回合，自己场上的「七音服」灵摆怪兽的攻击力上升自身的灵摆刻度×300。
-- ●5种类以上：可以选对方场上1张卡破坏。自己的灵摆区域有奇数的灵摆刻度存在的场合，再让自己从卡组抽1张。
-- ●7种类以上：可以从额外卡组把1只「大钢琴之七音服」怪兽特殊召唤。
function c56510115.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己的额外卡组的表侧表示的「七音服」灵摆怪兽种类的以下效果适用。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	e1:SetCountLimit(1,56510115+EFFECT_COUNT_CODE_OATH)
	-- 设置伤害步骤发动条件：仅允许在非伤害步骤或伤害步骤开始至伤害计算前发动（符合官方FAQ裁定）
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c56510115.target)
	e1:SetOperation(c56510115.operation)
	c:RegisterEffect(e1)
end
-- 种类统计过滤器：筛选额外卡组中表侧表示的「七音服」灵摆怪兽
function c56510115.cfilter(c)
	return c:IsSetCard(0x162) and c:IsType(TYPE_PENDULUM) and c:IsFaceup()
end
-- 奇数刻度过滤器：筛选灵摆区域中当前灵摆刻度大于0且为奇数的卡
function c56510115.slfilter(c)
	local scal=c:GetCurrentScale()
	return scal>0 and scal%2==1
end
-- 特殊召唤过滤器：筛选额外卡组中可特殊召唤且有可用额外怪兽区/箭头空位的「大钢琴之七音服」怪兽
function c56510115.spfilter(c,e,tp)
	-- 检查卡片是否为「大钢琴之七音服」、能否特殊召唤以及自己场上是否有可从额外卡组特召的空位
	return c:IsSetCard(0x1162) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 发动目标检查函数：确认自己额外卡组中表侧表示的「七音服」灵摆怪兽至少有3种类
function c56510115.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己额外卡组中表侧表示的「七音服」灵摆怪兽组
		local g=Duel.GetMatchingGroup(c56510115.cfilter,tp,LOCATION_EXTRA,0,nil)
		local ct=g:GetClassCount(Card.GetCode)
		return ct>=3
	end
end
-- 效果处理函数：根据处理时额外卡组表侧「七音服」灵摆怪兽种类数依次适用3种以上、5种以上、7种以上的效果
function c56510115.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时获取自己额外卡组中表侧表示的「七音服」灵摆怪兽组以统计种类数
	local g=Duel.GetMatchingGroup(c56510115.cfilter,tp,LOCATION_EXTRA,0,nil)
	local ct=g:GetClassCount(Card.GetCode)
	-- 检查自己灵摆区域是否存在奇数刻度且自己是否可以抽1张卡
	local draw=Duel.IsExistingMatchingCard(c56510115.slfilter,tp,LOCATION_PZONE,0,1,nil) and Duel.IsPlayerCanDraw(tp,1)
	local b1=ct>=3
	-- 判定是否满足5种类以上分支：额外表侧「七音服」灵摆怪兽>=5种且对方场上有卡
	local b2=ct>=5 and Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_ONFIELD,1,nil)
	-- 判定是否满足7种类以上分支：额外表侧「七音服」灵摆怪兽>=7种且额外卡组有可特召的「大钢琴之七音服」怪兽
	local b3=ct>=7 and Duel.IsExistingMatchingCard(c56510115.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	if b1 then
		-- ●3种类以上：这个回合，自己场上的「七音服」灵摆怪兽的攻击力上升自身的灵摆刻度×300。●5种类以上：可以选对方场上1张卡破坏。自己的灵摆区域有奇数的灵摆刻度存在的场合，再让自己从卡组抽1张。●7种类以上：可以从额外卡组把1只「大钢琴之七音服」怪兽特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetTargetRange(LOCATION_MZONE,0)
		e1:SetTarget(c56510115.atktg)
		e1:SetValue(c56510115.atkval)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 在玩家tp上注册持续到回合结束时的全域攻击力上升效果
		Duel.RegisterEffect(e1,tp)
	end
	-- 若满足5种类以上条件，询问玩家是否选对方场上1张卡破坏
	if b2 and Duel.SelectYesNo(tp,aux.Stringid(56510115,1)) then  --"是否选对方场上1张卡破坏？"
		-- 中断效果处理，使破坏处理与前面的攻击力上升视为不同时进行
		Duel.BreakEffect()
		-- 向自己弹出提示：请选择要破坏的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 不取对象地从对方场上选择1张卡
		local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
		-- 对所选的对方场上卡片播放选中提示动画
		Duel.HintSelection(dg)
		-- 【真实脚本缺陷/YGO402】破坏所选的对方场上卡片并判断破坏成功且满足奇数刻度抽卡条件；但e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW而漏掉了CATEGORY_DESTROY，导致依赖破坏分类检测的连锁效果（如星尘龙类）无法正确识别本卡包含破坏处理，应在SetCategory中补上CATEGORY_DESTROY
		if #dg>0 and Duel.Destroy(dg,REASON_EFFECT)>0 and draw then
			-- 中断效果处理，使抽卡与前面的破坏视为不同时进行（符合官方FAQ裁定）
			Duel.BreakEffect()
			-- 以效果原因让玩家自己从卡组抽1张卡
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
	-- 若满足7种类以上条件，询问玩家是否从额外卡组特殊召唤1只「大钢琴之七音服」怪兽
	if b3 and Duel.SelectYesNo(tp,aux.Stringid(56510115,2)) then  --"是否从额外卡组特殊召唤？"
		-- 中断效果处理，使特殊召唤与前面各分支视为不同时进行
		Duel.BreakEffect()
		-- 向自己弹出提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己额外卡组选择1只满足spfilter条件的「大钢琴之七音服」怪兽
		local sg=Duel.SelectMatchingCard(tp,c56510115.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
		if #sg==0 then return end
		-- 将所选的「大钢琴之七音服」怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 攻击力上升效果的目标过滤器：仅作用于自己怪兽区的「七音服」灵摆怪兽
function c56510115.atktg(e,c)
	return c:IsType(TYPE_PENDULUM) and c:IsSetCard(0x162)
end
-- 攻击力上升数值计算函数：返回该怪兽当前灵摆刻度×300
function c56510115.atkval(e,c)
	return c:GetCurrentScale()*300
end
