--ボーン・テンプル・ブロック
-- 效果：
-- 丢弃1张手卡。双方从对方墓地选择1只4星以下的怪兽在自己场上特殊召唤。这个效果特殊召唤的怪兽在下个回合的结束阶段时破坏。
function c47778083.initial_effect(c)
	-- 丢弃1张手卡。双方从对方墓地选择1只4星以下的怪兽在自己场上特殊召唤。这个效果特殊召唤的怪兽在下个回合的结束阶段时破坏。（【静态诊断/真实缺陷 YGO316】：e1 的 SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，遗漏了效果丢弃手卡对应的 CATEGORY_HANDES；且延时破坏全局效果 e1 的 SetReset 误含无效的 RESET_EVENT+RESETS_STANDARD。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c47778083.target)
	e1:SetOperation(c47778083.operation)
	c:RegisterEffect(e1)
end
-- 筛选函数：判定卡片是否为4星以下且能以效果特殊召唤到指定玩家场上的怪兽
function c47778083.filter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动前检查与取对象函数：校验手卡数及双方对方墓地是否存在可特召目标与双方怪兽区空位，并让双方按当前回合玩家优先顺序各选1只对象
function c47778083.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then
		-- 检查发动方手卡数量是否不为0
		return Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)~=0
			-- 检查对方墓地是否存在至少1只满足条件的4星以下怪兽可作为发动方的特召对象
			and Duel.IsExistingTarget(c47778083.filter,tp,0,LOCATION_GRAVE,1,nil,e,tp)
			-- 检查发动方主怪兽区是否有至少1个空位
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 检查发动方墓地是否存在至少1只满足条件的4星以下怪兽可作为对方的特召对象
			and Duel.IsExistingTarget(c47778083.filter,1-tp,0,LOCATION_GRAVE,1,nil,e,1-tp)
			-- 检查对方主怪兽区是否有至少1个空位
			and Duel.GetLocationCount(1-tp,LOCATION_MZONE,1-tp)>0
	end
	local tg=Group.CreateGroup()
	-- 按当前回合玩家优先、对方玩家在后的顺序依次遍历双方玩家
	for p in aux.TurnPlayers() do
		-- 向当前玩家发送选择要特殊召唤卡片的提示信息
		Duel.Hint(HINT_SELECTMSG,p,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让当前玩家从对方墓地选择1只满足条件的4星以下怪兽作为本连锁的对象
		local g=Duel.SelectTarget(p,c47778083.filter,p,0,LOCATION_GRAVE,1,1,nil,e,p)
		tg:Merge(g)
	end
	-- 设置连锁操作信息：登记将所选的双方对象怪兽特殊召唤（CATEGORY_SPECIAL_SUMMON，数量2）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tg,2,0,0)
end
-- 效果处理函数：先丢弃1张手卡，再将仍与连锁保持联系的对象分别特殊召唤到对方玩家场上，并注册下个回合结束阶段破坏的延时效果
function c47778083.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 【静态诊断/真实缺陷 YGO316】：让发动方以效果原因丢弃1张手卡，若实际丢弃数量为0则终止处理。但所属效果 e1 的 SetCategory 未包含 CATEGORY_HANDES（仅设置了 CATEGORY_SPECIAL_SUMMON），且 target 中也未设置 CATEGORY_HANDES 的操作信息，会导致依赖效果分类判断丢弃手卡的效果无法正确识别，应补设 CATEGORY_HANDES。
	if Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT+REASON_DISCARD)==0 then return end
	-- 获取当前连锁中所有仍然保持联系的对象卡片组
	local tg=Duel.GetTargetsRelateToChain()
	if #tg==0 then return end
	local c=e:GetHandler()
	local fid=c:GetFieldID()
	local sg=Group.CreateGroup()
	-- 按当前回合玩家优先的顺序依次遍历双方玩家
	for p in aux.TurnPlayers() do
		local tc=tg:Filter(Card.IsControler,nil,1-p):GetFirst()
		-- 若存在属于对方墓地的对象卡，则分步将其以表侧表示特殊召唤到该玩家场上
		if tc and Duel.SpecialSummonStep(tc,0,p,p,false,false,POS_FACEUP) then
			tc:RegisterFlagEffect(47778083,RESET_EVENT+RESETS_STANDARD,0,1,fid)
			tg:RemoveCard(tc)
			sg:AddCard(tc)
		end
	end
	-- 完成全部特殊召唤步骤的统一处理与时点结算
	Duel.SpecialSummonComplete()
	if #sg==0 then return end
	sg:KeepAlive()
	-- 这个效果特殊召唤的怪兽在下个回合的结束阶段时破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCondition(c47778083.descon)
	e1:SetOperation(c47778083.desop)
	-- 在效果标签中记录本批次标识 fid 与当前回合数，用于区分是否已进入下个回合
	e1:SetLabel(fid,Duel.GetTurnCount())
	e1:SetLabelObject(sg)
	-- 【静态诊断/真实缺陷 YGO334】：该 e1 是通过 Duel.RegisterEffect 注册的全局效果，引擎对全局效果的 Reset 仅响应 RESET_PHASE / RESET_CHAIN，此处包含的 RESET_EVENT+RESETS_STANDARD 属于无效标志会被引擎忽略（历史遗留误写），应简化为 e1:SetReset(RESET_PHASE+PHASE_END,2)。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
	-- 将延时破坏效果注册为由发动方持有的全局场地区域效果
	Duel.RegisterEffect(e1,tp)
end
-- 过滤函数：筛选仍带有本批次对应 fid 标记的卡片
function c47778083.desfilter(c,fid)
	return c:GetFlagEffectLabel(47778083)==fid
end
-- 延时破坏效果的触发条件函数：跳过发动当回合，并检查受标记的怪兽是否仍有存活在场的；若已全部离场则释放卡片组并重置自身效果
function c47778083.descon(e,tp,eg,ep,ev,re,r,rp)
	local fid,turnc=e:GetLabel()
	-- 若当前回合数仍等于发动时的回合数，则返回 false 不触发破坏
	if Duel.GetTurnCount()==turnc then return false end
	local g=e:GetLabelObject()
	if not g:IsExists(c47778083.desfilter,1,nil,fid) then
		g:DeleteGroup()
		e:Reset()
		return false
	else return true end
end
-- 延时破坏效果的处理函数：筛出本批次仍带有对应 fid 标记的怪兽并将其破坏
function c47778083.desop(e,tp,eg,ep,ev,re,r,rp)
	local fid,turnc=e:GetLabel()
	local g=e:GetLabelObject()
	local tg=g:Filter(c47778083.desfilter,nil,fid)
	-- 以效果原因破坏筛选出的这批特殊召唤怪兽
	Duel.Destroy(tg,REASON_EFFECT)
end
