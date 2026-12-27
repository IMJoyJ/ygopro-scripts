--エクソシスター・バディス
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：支付800基本分才能发动。从卡组选1只「救祓少女」怪兽，再从卡组选1只在那只怪兽有卡名记述的「救祓少女」怪兽。那2只怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段回到卡组。这张卡的发动后，直到回合结束时自己不是「救祓少女」怪兽不能从额外卡组特殊召唤。
function c77891946.initial_effect(c)
	-- ①：支付800基本分才能发动。从卡组选1只「救祓少女」怪兽，再从卡组选1只在那只怪兽有卡名记述的「救祓少女」怪兽。那2只怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段回到卡组。这张卡的发动后，直到回合结束时自己不是「救祓少女」怪兽不能从额外卡组特殊召唤。（同时设置这个卡名的卡在1回合只能发动1张的誓约限制）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,77891946+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c77891946.cost)
	e1:SetTarget(c77891946.target)
	e1:SetOperation(c77891946.activate)
	c:RegisterEffect(e1)
end
-- 定义发动代价函数cost：检查并支付800基本分
function c77891946.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测（chk==0）时检查自己是否能支付800基本分
	if chk==0 then return Duel.CheckLPCost(tp,800) end
	-- 让玩家支付800基本分作为发动代价
	Duel.PayLPCost(tp,800)
end
-- 定义第一只怪兽过滤函数spfilter1：筛选可特殊召唤的「救祓少女」怪兽，且卡组中存在另一只在其文本上有卡名记述的可特召「救祓少女」怪兽
function c77891946.spfilter1(c,e,tp)
	return c:IsSetCard(0x172) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查卡组中是否存在除该卡自身外、在其卡文中有卡名记述且可特殊召唤的「救祓少女」怪兽
		and Duel.IsExistingMatchingCard(c77891946.spfilter2,tp,LOCATION_DECK,0,1,c,e,tp,c)
end
-- 定义第二只怪兽过滤函数spfilter2：筛选可特殊召唤的「救祓少女」怪兽，且其卡名被记述在ec的文本中
function c77891946.spfilter2(c,e,tp,ec)
	return c:IsSetCard(0x172) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查ec的卡片文本是否记述了候选怪兽c的卡名
		and aux.IsCodeListed(ec,c:GetCode())
end
-- 定义发动目标与校验函数target：确认主要怪兽区有2个以上空位、存在合法的2只组合且未受【青眼精灵龙】限制同时特召2只以上
function c77891946.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测（chk==0）时检查自己主要怪兽区是否有至少2个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 并检查自己卡组是否存在满足spfilter1（能配对出第2只）的「救祓少女」怪兽
		and Duel.IsExistingMatchingCard(c77891946.spfilter1,tp,LOCATION_DECK,0,1,nil,e,tp)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133) end
	-- 登记连锁操作信息：从卡组特殊召唤2只怪兽（对象处理时确定）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,LOCATION_DECK)
end
-- 定义效果处理函数activate：从卡组特殊召唤配对的2只「救祓少女」怪兽、注册结束阶段回卡组延迟效果及回合额外特召自肃。【真实缺陷YGO356】：第39行（及第42行#g1==0）顶层早退return会跳过尾部发动后额外卡组特召自肃的注册
function c77891946.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	-- 【真实脚本缺陷 / YGO356】：此处顶层早退 return 会直接跳过函数尾部无条件的回合自肃 Duel.RegisterEffect（禁止从额外卡组特召非「救祓少女」怪兽）。按OCG规则，即使结算时怪兽区不足2格或受【青眼精灵龙】影响无法同时特召2只，只要这张卡的发动未被无效，发动后的额外卡组特召限制仍应适用。应改为条件分支包裹特召前半段逻辑（第42行 #g1==0 的早退亦同），或将自肃注册移至不受早退影响的位置
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=1 or Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 向自己发送选择第1只特殊召唤怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在卡组选择1只满足spfilter1的「救祓少女」怪兽作为g1
	local g1=Duel.SelectMatchingCard(tp,c77891946.spfilter1,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if #g1==0 then return end
	-- 向自己发送选择第2只特殊召唤怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在卡组选择1只除g1外、卡名记述在g1上的「救祓少女」怪兽作为g2
	local g2=Duel.SelectMatchingCard(tp,c77891946.spfilter2,tp,LOCATION_DECK,0,1,1,g1,e,tp,g1:GetFirst())
	g1:Merge(g2)
	local tc=g1:GetFirst()
	local fid=c:GetFieldID()
	while tc do
		-- 使用SpecialSummonStep分步特殊召唤选中的怪兽（表侧表示），以便后续统一结算
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
		tc:RegisterFlagEffect(77891946,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		tc=g1:GetNext()
	end
	-- 完成所有分步特殊召唤并统一触发相关召唤成功时点
	Duel.SpecialSummonComplete()
	g1:KeepAlive()
	-- 这个效果特殊召唤的怪兽在结束阶段回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCountLimit(1)
	e1:SetLabel(fid)
	e1:SetLabelObject(g1)
	e1:SetCondition(c77891946.tdcon)
	e1:SetOperation(c77891946.tdop)
	-- 注册结束阶段将带有本次标记（fid）的怪兽返回卡组的延迟持续效果
	Duel.RegisterEffect(e1,tp)
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	-- 这张卡的发动后，直到回合结束时自己不是「救祓少女」怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c77891946.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将本回合只能从额外卡组特殊召唤「救祓少女」怪兽的自肃效果注册到自己玩家（受第39/42行早退缺陷影响，未处理时会漏注册）
	Duel.RegisterEffect(e1,tp)
end
-- 定义标记过滤函数tdfilter：检查卡片的77891946号标记值是否等于本次效果的fid
function c77891946.tdfilter(c,fid)
	return c:GetFlagEffectLabel(77891946)==fid
end
-- 定义延迟回卡组条件函数tdcon：若组合中已无带标记的怪兽则释放Group并重置效果返回false，否则返回true
function c77891946.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	if not g:IsExists(c77891946.tdfilter,1,nil,e:GetLabel()) then
		g:DeleteGroup()
		e:Reset()
		return false
	else
		return true
	end
end
-- 定义延迟回卡组处理函数tdop：筛选出仍带本次标记的怪兽并将其返回卡组洗牌
function c77891946.tdop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local tg=g:Filter(c77891946.tdfilter,nil,e:GetLabel())
	-- 将符合条件的怪兽全部回到持有者卡组并洗切
	Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
-- 定义额外卡组特召自肃函数splimit：禁止从额外卡组特殊召唤非「救祓少女」怪兽
function c77891946.splimit(e,c)
	return not c:IsSetCard(0x172) and c:IsLocation(LOCATION_EXTRA)
end
