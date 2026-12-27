--黒魔術のカーテン
-- 效果：
-- 这张卡发动的回合，自己不能用这张卡的效果以外把怪兽召唤·反转召唤·特殊召唤。
-- ①：把基本分支付一半才能发动。从卡组把1只「黑魔术师」特殊召唤。
function c99789342.initial_effect(c)
	-- 记录本卡效果文本中记载了「黑魔术师」（46986414）卡名，供其他检索记载有「黑魔术师」卡名的卡的效果识别。
	aux.AddCodeList(c,46986414)
	-- ①：把基本分支付一半才能发动。从卡组把1只「黑魔术师」特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c99789342.cost)
	e1:SetTarget(c99789342.target)
	e1:SetOperation(c99789342.activate)
	c:RegisterEffect(e1)
end
-- 卡片发动的代价与誓约检查函数：检测发动方本回合是否尚未进行过召唤、反转召唤和特殊召唤。
function c99789342.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认发动方本回合尚未进行过召唤（不含通常召唤的里侧放置）。
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_SUMMON)==0
		-- 发动前检查：确认发动方本回合尚未进行过反转召唤和特殊召唤。
		and Duel.GetActivityCount(tp,ACTIVITY_FLIPSUMMON)==0 and Duel.GetActivityCount(tp,ACTIVITY_SPSUMMON)==0 end
	-- 让发动方支付当前基本分的一半（向下取整）作为发动代价。
	Duel.PayLPCost(tp,math.floor(Duel.GetLP(tp)/2))
	-- 这张卡发动的回合，自己不能用这张卡的效果以外把怪兽特殊召唤。（誓约限制；注意 sumlimit 第40行未对 se 判空）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c99789342.sumlimit)
	-- 将禁止用本卡效果以外进行特殊召唤的誓约效果 e1 注册给发动方玩家 tp。
	Duel.RegisterEffect(e1,tp)
	-- 这张卡发动的回合，自己不能用这张卡的效果以外把怪兽召唤·反转召唤。（本片段同时包含后续 sumlimit/filter/target/activate 辅助函数的代码上下文）
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetTargetRange(1,0)
	-- 将禁止召唤的誓约效果 e2 注册给发动方玩家 tp。
	Duel.RegisterEffect(e2,tp)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
	-- 将从 e2 克隆出的禁止反转召唤的誓约效果 e3 注册给发动方玩家 tp。
	Duel.RegisterEffect(e3,tp)
end
-- 特殊召唤限制效果 e1 的目标回调：通过比较引起特殊召唤的效果 se 的持有卡是否等于本卡，仅放行本卡自身的效果（注意第40行未对 se 判空）。
function c99789342.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 【真实缺陷/YGO389】EFFECT_CANNOT_SPECIAL_SUMMON 的 SetTarget 回调直接调用 se:GetHandler()，缺少对第7参数 se 的判空保护。在非效果引起的特殊召唤（如规则特招手续/灵摆召唤）或非连锁 IsPlayerCanSpecialSummon* 校验路径中 se 可能为 nil，此时会触发 Lua 运行时报错（attempt to index a nil value）；应改为 return not se or e:GetHandler()~=se:GetHandler()，使 se 为 nil 时同样被禁止。
	return e:GetHandler()~=se:GetHandler()
end
-- 特殊召唤目标过滤器：筛选卡号为「黑魔术师」（46986414）且可以被此效果特殊召唤的怪兽。
function c99789342.filter(c,e,tp)
	return c:IsCode(46986414) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动前检查函数：确认自己怪兽区至少有1个空位，且卡组中存在至少1只符合条件的「黑魔术师」。
function c99789342.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己主要怪兽区仍有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查：确认自己卡组中至少存在1只满足 c99789342.filter 条件的「黑魔术师」。
		and Duel.IsExistingMatchingCard(c99789342.filter,tp,LOCATION_DECK,0,1,nil,e,tp)
	end
	-- 设置当前连锁的操作信息：包含特殊召唤分类，预计从自己卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：结算时确认怪兽区仍有空位，从卡组选1只「黑魔术师」表侧表示特殊召唤到自己场上。
function c99789342.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 结算前再次检查自己怪兽区是否有空位，若已无空位则不执行特殊召唤直接返回。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动方玩家发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动方从卡组中选择1只符合 c99789342.filter 条件的「黑魔术师」。
	local g=Duel.SelectMatchingCard(tp,c99789342.filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「黑魔术师」以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
