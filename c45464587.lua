--ＧＰ－アニヒレーター
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：对方回合，以场上1只融合·同调·超量·连接怪兽为对象才能发动（自己基本分比对方少的场合，这个效果的对象可以变成2只）。那只怪兽破坏。
-- ②：这张卡的①的效果发动的回合的结束阶段发动。这张卡回到额外卡组，从自己的卡组·墓地把1只「黄金荣耀-暗杀者」特殊召唤。
local s,id,o=GetID()
-- 初始化「黄金荣耀-灭杀者」：记录「黄金荣耀-暗杀者」卡名列表，设置同调召唤手续与苏生限制，并注册①效果e1（对方回合破坏场上额外怪兽）和②效果e2（结束阶段回额外卡组并特召「黄金荣耀-暗杀者」）
function s.initial_effect(c)
	-- 记录这张卡的文本中提及了「黄金荣耀-暗杀者」(60203670)的卡名
	aux.AddCodeList(c,60203670)
	-- 设置同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：对方回合，以场上1只融合·同调·超量·连接怪兽为对象才能发动（自己基本分比对方少的场合，这个效果的对象可以变成2只）。那只怪兽破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"破坏怪兽"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCondition(s.descon)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- ②：这张卡的①的效果发动的回合的结束阶段发动。这张卡回到额外卡组，从自己的卡组·墓地把1只「黄金荣耀-暗杀者」特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动条件函数：仅在对方回合才能发动
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方（1-tp）
	return Duel.GetTurnPlayer()==1-tp
end
-- 定义①效果的破坏对象过滤函数：表侧表示的融合·同调·超量·连接怪兽
function s.desfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
end
-- 定义①效果的发动检查与取对象函数：校验场上存在可作为对象的目标，按基本分对比决定取1只或1～2只，设置破坏操作信息并登记本回合已发动①效果的标记
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】对象转移校验缺少区域限定：此处仅调用 s.desfilter(chkc) 而未检查 chkc:IsLocation(LOCATION_MZONE)，与下文 Duel.IsExistingTarget/SelectTarget 限定的怪兽区不一致。实际影响：若连锁暗迁士等转移对象效果，对象可能被非法转移至魔陷区的表侧融合/同调/超量/连接怪兽卡或除外区的表侧额外怪兽。正确写法应为：if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.desfilter(chkc) end
	if chkc then return s.desfilter(chkc) end
	-- 检查发动合法性（chk==0）：确认双方怪兽区至少存在1只满足 s.desfilter 且可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	local g=nil
	-- 判断自己基本分是否低于对方，决定对象数量上限
	if Duel.GetLP(tp)<Duel.GetLP(1-tp) then
		-- 向己方发送选择提示：请选择要破坏的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 自己LP低于对方时，从双方怪兽区选择1～2只满足条件的怪兽作为对象
		g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,2,nil)
	else
		-- 向己方发送选择提示：请选择要破坏的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 自己LP不低于对方时，从双方怪兽区选择1只满足条件的怪兽作为对象
		g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	end
	-- 设置当前连锁的破坏操作信息，记录待破坏对象卡及其数量
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end
-- 定义①效果的处理函数：筛出仍与效果保持联系且仍为怪兽的对象卡并破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的所有对象卡，筛选出仍与效果e有联系且属于怪兽类型的卡片组
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e):Filter(Card.IsType,nil,TYPE_MONSTER)
	if tg:GetCount()>0 then
		-- 以效果破坏筛选出的目标怪兽
		Duel.Destroy(tg,REASON_EFFECT)
	end
end
-- 定义②效果的发动条件函数：检查这张卡身上是否存在本回合①效果已发动时登记的标记
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)>0
end
-- 定义②效果的发动检查与操作信息函数：必发效果始终可发动，登记回额外卡组与特召操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置将这张卡返回额外卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,e:GetHandler(),1,0,0)
	-- 设置从自己卡组·墓地特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_DECK)
end
-- 定义②效果的特召过滤函数：卡号为「黄金荣耀-暗杀者」(60203670)且可以正常特殊召唤
function s.spfilter(c,e,tp)
	return c:IsCode(60203670) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的处理函数：将仍与效果有联系的这张卡回到额外卡组后，若有怪兽区空位则从卡组·墓地选1只「黄金荣耀-暗杀者」表侧特殊召唤
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsExtraDeckMonster()
		-- 将这张卡送回额外卡组并确认其确实进入额外卡组（SEQ_DECKTOP对额外卡组怪兽即回到额外卡组）
		and Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_EFFECT)~=0 and c:IsLocation(LOCATION_EXTRA)
		-- 检查自己怪兽区是否至少有1个可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向己方发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地·卡组中选择1只满足 s.spfilter 且不受王家长眠之谷影响的「黄金荣耀-暗杀者」
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil,e,tp)
		if #g>0 then
			-- 将选中的「黄金荣耀-暗杀者」以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
