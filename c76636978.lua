--スターダスト・ドラゴン－ヴィクテム・サンクチュアリ
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次，同一连锁上不能发动。
-- ①：对方连锁自己的效果的发动把魔法·陷阱·怪兽的效果发动时，把这张卡解放才能发动。那个对方的效果的发动无效并破坏。
-- ②：自己怪兽被解放的自己·对方回合，把墓地的这张卡除外才能发动。从额外卡组把1只「星尘」同调怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片：设置同调召唤手续（调整+调整以外的怪兽1只以上）与苏生限制，注册①解放自身无效并破坏对方连锁效果、②墓地除外从额外卡组特招「星尘」同调怪兽，以及全局解放事件监听
function s.initial_effect(c)
	-- 为这张卡添加同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：对方连锁自己的效果的发动把魔法·陷阱·怪兽的效果发动时，把这张卡解放才能发动。那个对方的效果的发动无效并破坏。（这个卡名的①②的效果1回合各能使用1次，同一连锁上不能发动。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动无效"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	-- 【真实脚本缺陷/YGO364】监听EVENT_CHAINING并执行Duel.NegateActivation的诱发即时效果e1同时缺少EFFECT_FLAG_DAMAGE_STEP与EFFECT_FLAG_DAMAGE_CAL标志；经官方FAQ核实（cid=22696），①效果明确可在伤害步骤发动，当前写法导致伤害步骤中无法连锁发动，应补充e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.negcon)
	e1:SetCost(s.cost)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)
	-- ②：自己怪兽被解放的自己·对方回合，把墓地的这张卡除外才能发动。从额外卡组把1只「星尘」同调怪兽特殊召唤。（这个卡名的①②的效果1回合各能使用1次，同一连锁上不能发动。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.sscon)
	-- 设置②效果代价为aux.bfgcost：检查并把墓地的这张卡作为代价表侧除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sstg)
	e2:SetOperation(s.ssop)
	c:RegisterEffect(e2)
	if not s.global_check then
		s.global_check=true
		-- 注册全局解放事件监听效果ge1，记录当回合有自己怪兽被解放的玩家标识，并实现①②效果的条件、代价、目标与处理逻辑
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_RELEASE)
		ge1:SetOperation(s.checkop)
		-- 全局注册解放事件监听效果ge1，用于在自己怪兽被解放时标记当回合可发动②效果
		Duel.RegisterEffect(ge1,0)
	end
end
-- ①效果发动条件函数：检查当前连锁能否被无效，且上一连锁为自己发动的效果、当前连锁为对方发动的效果
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【语义不匹配/YGO347】使用Duel.IsChainDisablable(ev)检查连锁能否被无效，但negop结算执行的是Duel.NegateActivation(ev)（发动无效）；语义上应改用Duel.IsChainNegatable(ev)。注：核查当前ocgcore源码可知，在非chain_solving的发动时机检查下IsChainDisablable与IsChainNegatable均直接返回true，暂无运行时偏差，但仍属API配对不规范
	if not Duel.IsChainDisablable(ev) then return false end
	-- 获取上一连锁（ev-1）的发动效果te与发动玩家p
	local te,p=Duel.GetChainInfo(ev-1,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
	return te and p==tp and rp==1-tp
end
-- 额外代价过滤函数：检查墓地中可作为代价除外且带有84012625（光来奇迹/替代解放效果）的卡
function s.excostfilter(c,tp)
	return c:IsAbleToRemoveAsCost() and c:IsHasEffect(84012625,tp)
end
-- ①效果代价函数：支持将自身解放，若为「星尘」卡且墓地存在替代解放除外效果的卡则允许二选一代替解放除外
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Group.CreateGroup()
	local c=e:GetHandler()
	if c:IsReleasable() then g:AddCard(c) end
	-- 若本卡为「星尘」（0xa3）卡，将自己墓地满足excostfilter的替代解放卡并入候选组g
	if c:IsSetCard(0xa3) then g:Merge(Duel.GetMatchingGroup(s.excostfilter,tp,LOCATION_GRAVE,0,nil,tp)) end
	if chk==0 then return #g>0 end
	local tc
	if #g>1 then
		-- 向玩家tp发送提示消息：请选择要解放或代替解放除外的卡
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(84012625,0))  --"请选择要解放或代替解放除外的卡"
		tc=g:Select(tp,1,1,nil):GetFirst()
	else
		tc=g:GetFirst()
	end
	local te=tc:IsHasEffect(84012625,tp)
	if te then
		-- 若选择了带有84012625替代效果的卡，则以代价和替代原因将其表侧除外
		Duel.Remove(tc,POS_FACEUP,REASON_COST+REASON_REPLACE)
	else
		-- 否则将选择的卡片（自身）作为代价解放
		Duel.Release(tc,REASON_COST)
	end
end
-- ①效果目标函数：检查同一连锁上未使用过本卡名①②效果，登记发动无效与破坏的操作信息，并记录本连锁使用标识
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）本连锁内尚未发动过「星尘龙-牺牲者的圣域」的①或②效果
	if chk==0 then return Duel.GetFlagEffect(tp,id+o)==0 end
	-- 登记当前连锁的发动无效操作信息（CATEGORY_NEGATE），目标为eg
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若对方发动效果的卡片可被破坏且与该效果有联系，登记破坏操作信息（CATEGORY_DESTROY）
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
	-- 为tp注册持续到当前连锁结束（RESET_CHAIN）的标识效果，限制同一连锁上不能再次发动①或②效果
	Duel.RegisterFlagEffect(tp,id+o,RESET_CHAIN,0,1)
end
-- ①效果处理函数：使对方连锁ev的发动无效，若成功且对方卡片仍与该连锁有联系则将其破坏
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的发动无效，并判断发动该效果的卡片是否仍与连锁ev有联系
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev) then
		-- 将对方发动效果的卡片eg以效果原因破坏
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- 解放过滤函数：检查被解放的卡前控制者为p且前位置为怪兽区或原本类型是怪兽
function s.chkfilter(c,p)
	return c:GetPreviousControler()==p and (c:IsPreviousLocation(LOCATION_MZONE) or c:IsType(TYPE_MONSTER))
end
-- 全局解放事件处理函数：检查是否有玩家自己怪兽被解放并登记当回合标识
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		if eg:IsExists(s.chkfilter,1,nil,p) then
			-- 为当回合有自己怪兽被解放的玩家p注册持续到回合结束的标识效果（id）
			Duel.RegisterFlagEffect(p,id,RESET_PHASE+PHASE_END,0,1)
		end
	end
end
-- ②效果发动条件函数：判断自己本回合是否有自己怪兽被解放
function s.sscon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查玩家tp是否存在本回合自己怪兽被解放的标识效果（数量大于0）
	return Duel.GetFlagEffect(tp,id)>0
end
-- ②效果特殊召唤过滤函数：筛选额外卡组中可被特招的「星尘」（0xa3）同调怪兽且有可用的额外卡组特招格子
function s.ssfilter(c,e,tp)
	return c:IsSetCard(0xa3) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsType(TYPE_SYNCHRO)
		-- 检查从额外卡组特殊召唤该怪兽c到自己场上时是否有可用的怪兽区空位
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②效果目标函数：检查额外卡组有符合条件的怪兽且同一连锁上未发动过本卡名①②效果
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）额外卡组是否存在可特殊召唤的「星尘」同调怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
		-- 同时检查当前连锁内尚未发动过「星尘龙-牺牲者的圣域」的①或②效果
		and Duel.GetFlagEffect(tp,id+o)==0 end
	-- 登记当前连锁的特殊召唤操作信息（CATEGORY_SPECIAL_SUMMON），范围是tp的额外卡组
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 为tp注册持续到当前连锁结束（RESET_CHAIN）的标识效果，限制同一连锁上不能再次发动①或②效果
	Duel.RegisterFlagEffect(tp,id+o,RESET_CHAIN,0,1)
end
-- ②效果处理函数：从额外卡组选择1只「星尘」同调怪兽特殊召唤到自己场上
function s.ssop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从额外卡组选择1只符合条件的「星尘」同调怪兽
	local g=Duel.SelectMatchingCard(tp,s.ssfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
