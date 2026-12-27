--沈黙の闘者－サイレント・マジシャン
-- 效果：
-- 这张卡不能通常召唤。「沉默斗者-沉默魔术师」1回合1次在把自己场上1只7星以下的魔法师族·战士族怪兽解放的场合才能特殊召唤。
-- ①：这张卡1回合只有1次不会被战斗·效果破坏。
-- ②：1回合最多2次，每次对方抽卡才能发动。自己抽1张。对方用自身的卡的效果抽卡的场合，作为代替让自己抽出那个数量。
-- ③：只要自己手卡是6张以上，对方发动的魔法卡的效果无效化。
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制，注册不可通常召唤限制、1回合1次解放7星以下魔法师族·战士族怪兽的手卡特殊召唤手续、每回合1次战破/效破抗性、用于记录对方抽卡张数的连续追踪机制与②的诱发抽卡效果，以及③的对方魔法卡效果无效化永续效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 「沉默斗者-沉默魔术师」1回合1次在把自己场上1只7星以下的魔法师族·战士族怪兽解放的场合才能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ①：这张卡1回合只有1次不会被战斗·效果破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e3:SetCountLimit(1)
	e3:SetValue(s.indct)
	c:RegisterEffect(e3)
	if not s.rec then
		s.era=0
		s.visible=0
		s.rec={}
	end
	local prop=EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL
	-- ②的辅助监听效果（不入连锁）：在对方发生EVENT_DRAW时记录对方本次应对应的自己抽卡数量及所属era窗口。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_DRAW)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(prop)
	e4:SetOperation(s.regop)
	c:RegisterEffect(e4)
	-- ②的辅助监听效果（不入连锁）：在连锁C1发动时推进era窗口计数，用于区分不同连锁产生的抽卡事件。
	local e4b=Effect.CreateEffect(c)
	e4b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4b:SetCode(EVENT_CHAINING)
	e4b:SetRange(LOCATION_MZONE)
	e4b:SetProperty(prop)
	e4b:SetOperation(s.chainop)
	c:RegisterEffect(e4b)
	-- ②的辅助监听效果（不入连锁）：在连锁结束时同步visible为当前era并清理过期窗口的抽卡记录。
	local e4c=Effect.CreateEffect(c)
	e4c:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4c:SetCode(EVENT_CHAIN_END)
	e4c:SetRange(LOCATION_MZONE)
	e4c:SetProperty(prop)
	e4c:SetOperation(s.cendop)
	c:RegisterEffect(e4c)
	-- ②：1回合最多2次，每次对方抽卡才能发动。自己抽1张。对方用自身的卡的效果抽卡的场合，作为代替让自己抽出那个数量。
	local e4d=Effect.CreateEffect(c)
	e4d:SetDescription(aux.Stringid(id,0))  --"抽卡"
	e4d:SetCategory(CATEGORY_DRAW)
	e4d:SetProperty(EFFECT_FLAG_DELAY)
	e4d:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4d:SetRange(LOCATION_MZONE)
	e4d:SetCode(EVENT_DRAW)
	e4d:SetCountLimit(2)
	e4d:SetCondition(s.drcon)
	e4d:SetTarget(s.drtg)
	e4d:SetOperation(s.drop)
	c:RegisterEffect(e4d)
	-- ③：只要自己手卡是6张以上，对方发动的魔法卡的效果无效化。
	local e5=Effect.CreateEffect(c)
	-- 【代码瑕疵/YGO402】e5是不入连锁的EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS效果（在EVENT_CHAIN_SOLVING时直接调用Duel.NegateEffect(ev)），SetCategory仅用于入连锁效果，此处设置CATEGORY_DISABLE无实际作用（模板残留），建议移除。
	e5:SetCategory(CATEGORY_DISABLE)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_CHAIN_SOLVING)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCondition(s.discon)
	e5:SetOperation(s.disop)
	c:RegisterEffect(e5)
end
-- 过滤函数：筛选种族为战士族或魔法师族、等级在7星以下、解放后自己主要怪兽区仍有空位，且属于自己控制或处于表侧表示的怪兽。
function s.spfilter(c,tp)
	return c:IsRace(RACE_WARRIOR+RACE_SPELLCASTER) and c:IsLevelBelow(7)
		-- 校验解放该怪兽后自己主要怪兽区至少有1个空位，且该怪兽为自己控制或表侧表示。
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续条件函数：检查当前是否存在满足spfilter的可按REASON_SPSUMMON解放的怪兽。
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己场上是否存在至少1只满足spfilter且可因特殊召唤原因解放的怪兽。
	return Duel.CheckReleaseGroupEx(tp,s.spfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续目标选择函数：获取满足spfilter的可解放怪兽并让玩家选择1只暂存至LabelObject，若取消则返回false。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取玩家tp场上可因特殊召唤原因解放且满足spfilter的怪兽卡片组。
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(s.spfilter,nil,tp)
	-- 向玩家tp发送提示，说明需要选择要解放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续处理函数：读取此前选择的解放目标怪兽并按REASON_SPSUMMON解放。
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local tc=e:GetLabelObject()
	-- 以REASON_SPSUMMON原因将选定的怪兽tc解放。
	Duel.Release(tc,REASON_SPSUMMON)
end
-- 破坏抗性数值判定函数：当破坏原因包含战斗破坏或效果破坏时返回true，消耗本回合1次破坏抗性。
function s.indct(e,re,r,rp)
	return bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0
end
-- 抽卡张数计算函数：若对方以自身卡的效果（REASON_EFFECT且rp为对方）抽卡且数量ev大于0则返回ev，否则返回1。
function s.drawcount(tp,ev,r,rp)
	if r==REASON_EFFECT and rp==1-tp and ev>0 then
		return ev
	end
	return 1
end
-- 打开/推进抽卡记录窗口函数：无连锁时直接推进era并同步visible；连锁中若本连锁尚未登记flag则登记RESET_CHAIN标识并推进era。
function s.openwin()
	-- 检查当前是否处于连锁之外（Duel.GetCurrentChain()==0）。
	if Duel.GetCurrentChain()==0 then
		s.era=s.era+1
		s.visible=s.era
	-- 若在连锁中，检查玩家0的本连锁标识效果id是否尚未注册。
	elseif Duel.GetFlagEffect(0,id)==0 then
		-- 为玩家0注册RESET_CHAIN重置的标识效果id，确保同一连锁内只推进一次era。
		Duel.RegisterFlagEffect(0,id,RESET_CHAIN,0,1)
		s.era=s.era+1
	end
end
-- 向全局表s.rec中按这张卡的FieldID追加一条包含抽卡数量n与当前窗口era的记录。
function s.addrec(c,n)
	local fid=c:GetFieldID()
	local t=s.rec[fid]
	if not t then
		t={}
		s.rec[fid]=t
	end
	t[#t+1]={n=n,era=s.era}
end
-- EVENT_DRAW连续记录操作函数：若为新的抽卡事件组则更新seen并打开窗口；若抽卡方为对方则记录对应的可抽卡数量。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	if s.seen~=eg then
		s.seen=eg
		s.openwin()
	end
	if ep==tp then return end
	s.addrec(e:GetHandler(),s.drawcount(tp,ev,r,rp))
end
-- EVENT_CHAINING连续监听操作函数：仅在C1发动且本连锁尚未标记时注册RESET_CHAIN标识并推进era窗口。
function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	if ev~=1 then return end
	-- 若本连锁已经注册了标识效果id则直接返回，避免重复推进era。
	if Duel.GetFlagEffect(0,id)~=0 then return end
	-- 为玩家0注册在当前连锁结束时重置的标识效果id。
	Duel.RegisterFlagEffect(0,id,RESET_CHAIN,0,1)
	s.era=s.era+1
end
-- EVENT_CHAIN_END连续清理操作函数：将visible推进至当前era，并仅保留s.rec中era等于visible的有效记录。
function s.cendop(e,tp,eg,ep,ev,re,r,rp)
	s.visible=s.era
	for fid,t in pairs(s.rec) do
		local nt={}
		for i=1,#t do
			if t[i].era==s.visible then
				nt[#nt+1]=t[i]
			end
		end
		s.rec[fid]=nt
	end
end
-- 查询函数：读取这张卡FieldID在当前visible窗口中记录的所有抽卡张数，筛选出当前玩家可以合法抽取的数量列表。
function s.available(c)
	local t=s.rec[c:GetFieldID()]
	local list={}
	if not t then return list end
	local tp=c:GetControler()
	for i=1,#t do
		local n=t[i].n
		-- 判断记录属于当前visible窗口且玩家tp当前可以效果抽n张卡。
		if t[i].era==s.visible and Duel.IsPlayerCanDraw(tp,n) then
			list[#list+1]=n
		end
	end
	return list
end
-- 去重函数：从抽卡张数列表中提取不重复的候选数值列表供宣言选择。
function s.distinct(list)
	local seen={}
	local opts={}
	for i=1,#list do
		local n=list[i]
		if not seen[n] then
			seen[n]=true
			opts[#opts+1]=n
		end
	end
	return opts
end
-- 消费记录函数：从这张卡FieldID对应的s.rec列表中移除一条当前visible窗口且数量为n的记录。
function s.remove_one(c,n)
	local t=s.rec[c:GetFieldID()]
	if not t then return end
	for i=1,#t do
		if t[i].era==s.visible and t[i].n==n then
			table.remove(t,i)
			return
		end
	end
end
-- 效果②的发动条件函数：要求本次EVENT_DRAW的抽卡玩家ep不是自己（即对方抽卡）。
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- 效果②的target函数：获取可用抽卡数量列表，多种可选数量时让玩家宣言，单一种时直接提示对方数值，随后消费对应记录并设置抽卡操作信息。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler() or e:GetOwner()
	local list=s.available(c)
	if chk==0 then return #list>0 end
	local opts=s.distinct(list)
	local n=opts[1]
	if #opts>1 then
		-- 向玩家tp发送提示，说明接下来要选择抽卡张数。
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))  --"选择抽卡张数"
		-- 让玩家tp在去重后的候选数量opts中宣言本次要抽的卡数量。
		n=Duel.AnnounceNumber(tp,table.unpack(opts))
	else
		-- 向对方玩家提示本次已确定要抽取的张数n。
		Duel.Hint(HINT_NUMBER,1-tp,n)
	end
	s.remove_one(c,n)
	-- 将当前连锁的对象玩家设置为自己tp。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为本次抽卡张数n。
	Duel.SetTargetParam(n)
	-- 设置当前连锁的CATEGORY_DRAW操作信息，声明自己tp将抽n张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,n)
end
-- 效果②的处理函数：读取连锁对象玩家和抽卡张数参数，执行效果抽卡。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中设置的target player和target param（抽卡玩家与张数）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因（REASON_EFFECT）抽d张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 效果③的适用条件函数：要求处理中的连锁由对方发动、属于魔法卡（TYPE_SPELL），且自己手卡数量不少于6张。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断是否满足对方发动、为魔法卡且自己手卡数>=6。
	return rp==1-tp and re:IsActiveType(TYPE_SPELL) and Duel.GetMatchingGroupCount(aux.TRUE,tp,LOCATION_HAND,0,nil)>=6
end
-- 效果③的处理函数：弹出这张卡的发动/适用提示动画，并将该魔法卡的连锁效果无效化。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方玩家显示本卡（id）的卡片效果提示动画。
	Duel.Hint(HINT_CARD,0,id)
	-- 使正在处理的对方魔法卡连锁ev的效果无效。
	Duel.NegateEffect(ev)
end
