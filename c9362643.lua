--レイズ・ムーンの煌めき
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次，①②的效果发动的决斗中，自己不能用抽卡以外的方法从卡组把卡加入手卡。
-- ①：从额外卡组把1只「盈彩月夜」超量怪兽特殊召唤，把这张卡作为那超量素材。那之后，可以让自己墓地的「盈彩月夜」卡全部回到卡组。
-- ②：把墓地的这张卡除外才能发动。自己抽1张。
local s,id,o=GetID()
-- 初始化卡片效果：注册①发动效果 e1、②墓地除外抽卡效果 e2，并注册全局持续效果 ge1 记录非抽卡从卡组加入手卡的行为。
function s.initial_effect(c)
	-- ①：从额外卡组把1只「盈彩月夜」超量怪兽特殊召唤，把这张卡作为那超量素材。那之后，可以让自己墓地的「盈彩月夜」卡全部回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次，②：把墓地的这张卡除外才能发动。自己抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"抽卡效果"
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.drcost)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
	if not s.global_check then
		s.global_check=true
		-- ①②的效果发动的决斗中，自己不能用抽卡以外的方法从卡组把卡加入手卡。（通过全局持续效果记录本决斗中是否已有从卡组非抽卡加入手卡的行为）
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_HAND)
		ge1:SetOperation(s.checkop)
		-- 为全局决斗注册监控卡片加入手卡事件的持续效果 ge1。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 全局事件回调：遍历加入手卡的卡片组，若存在非抽卡原因且原位置为卡组的卡，则给操作玩家 rp 注册计数标识。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 使用 aux.Next 遍历本次事件中所有加入手卡的卡片 tc。
	for tc in aux.Next(eg) do
		if not tc:IsReason(REASON_DRAW) and tc:IsPreviousLocation(LOCATION_DECK) then
			-- 给玩家 rp 注册标识效果（id），记录该玩家在本场决斗中曾用抽卡以外的方法从卡组把卡加入手卡。
			Duel.RegisterFlagEffect(rp,id,0,0,1)
		end
	end
end
-- ①②效果共用的誓约代价函数：检查本决斗是否未曾非抽卡从卡组检索，并施加整个决斗期间禁止非抽卡从卡组加入手卡的限制。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：要求控制者 tp 在本决斗中未记录到非抽卡从卡组加入手卡的标识（GetFlagEffect==0）。
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
	-- ①②的效果发动的决斗中，自己不能用抽卡以外的方法从卡组把卡加入手卡。（无 reset 持续整个决斗）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_TO_HAND)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	-- 限定禁止加入手卡的范围为位于卡组（LOCATION_DECK）的卡。
	e1:SetTarget(aux.TargetBoolFunction(Card.IsLocation,LOCATION_DECK))
	-- 向控制者 tp 注册整个决斗持续的限制效果 e1（因未调用 SetReset，誓约生效至决斗结束）。
	Duel.RegisterEffect(e1,tp)
end
-- 额外卡组怪兽过滤函数：属于「盈彩月夜」(0x1ec)字段的超量怪兽、可被特殊召唤且存在可用的额外卡组特殊召唤格子。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1ec) and c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查把怪兽 c 从额外卡组特殊召唤到自己场上的可用格子数是否大于0。
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 效果①的目标处理函数：检查是否作为魔陷卡发动、额外卡组是否有可特召目标以及本卡是否可作为超量素材，并声明特召操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsHasType(EFFECT_TYPE_ACTIVATE)
		-- 发动校验之一：检查额外卡组是否存在至少1只满足 spfilter 条件的「盈彩月夜」超量怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
		and e:GetHandler():IsCanOverlay() end
	-- 设置当前连锁的特殊召唤操作信息：预计从 tp 的额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 墓地回收过滤函数：属于「盈彩月夜」(0x1ec)字段且可以回到卡组。
function s.tdfilter(c)
	return c:IsSetCard(0x1ec) and c:IsAbleToDeck()
end
-- 效果①的效果处理函数：从额外卡组特召1只「盈彩月夜」超量怪兽并把自身叠放为其超量素材，之后可选将墓地的「盈彩月夜」卡全部洗回卡组。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向控制者 tp 发送选择要特殊召唤的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者 tp 从额外卡组选择1只满足 spfilter 条件的「盈彩月夜」超量怪兽并取出该卡 tc。
	local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
	-- 以表侧表示特殊召唤所选超量怪兽 tc，并确认其成功特召且当前位于怪兽区。
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 and tc:IsLocation(LOCATION_MZONE)
		and c:IsLocation(LOCATION_ONFIELD) and c:IsRelateToChain() and c:IsCanOverlay() then
		c:CancelToGrave()
		-- 将自身 c 作为超量素材叠放在刚特殊召唤的超量怪兽 tc 之下。
		Duel.Overlay(tc,Group.FromCards(c))
		-- 检查自己墓地是否存在不受王家长眠之谷影响的「盈彩月夜」可回卡组卡片。
		if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE,0,1,nil)
			-- 询问控制者 tp 是否将自己墓地的「盈彩月夜」卡全部回到卡组。
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否让卡回到卡组？"
			-- 中断当前效果，使之后的回收卡组与前面的特召及叠放视为不同时处理（对应卡文「那之后」）。
			Duel.BreakEffect()
			-- 获取自己墓地中所有不受王家长眠之谷影响的「盈彩月夜」可回卡组卡片组成卡片组 g。
			local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE,0,nil)
			-- 检查卡片组 g 是否受到王家长眠之谷效果影响需要无效该连锁处理；若是则终止。
			if aux.NecroValleyNegateCheck(g) then return end
			-- 将墓地的「盈彩月夜」卡全部返回持有者卡组并洗切；[诊断确认/YGO402-真缺陷] 效果 e1 的 Operation 确实调用了 Duel.SendtoDeck 执行回收处理，但第10行 e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION) 漏标了 CATEGORY_TODECK；影响：依赖 IsHasCategory(CATEGORY_TODECK) 的判定可能漏识别，正确思路：将 SetCategory 补充为 CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION+CATEGORY_TODECK。
			Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end
-- 效果②的发动代价函数：同时执行把墓地自身除外以及施加决斗中禁止非抽卡检索的誓约代价。
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：同时检查墓地自身是否可除外作为代价，以及本决斗是否未曾非抽卡从卡组把卡加入手卡。
	if chk==0 then return aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk) and s.cost(e,tp,eg,ep,ev,re,r,rp,chk) end
	-- 调用 aux.bfgcost 将墓地的这张卡以代价原因除外。
	aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
end
-- 效果②的目标处理函数：检查自己能否抽1张卡，设置对象玩家与抽卡数量并声明抽卡操作信息。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：检查控制者 tp 是否可以以效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为 tp。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数）设置为 1。
	Duel.SetTargetParam(1)
	-- 设置当前连锁的抽卡操作信息：预计 tp 抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果②的效果处理函数：读取连锁目标玩家与参数后执行抽卡。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家 p 与抽卡数量 d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因抽取 d 张卡（1张）。
	Duel.Draw(p,d,REASON_EFFECT)
end
