--沈黙の闘者－サイレント・マジシャン
local s,id,o=GetID()
-- 初始化卡片效果，注册苏生限制、特殊召唤规则、抗破坏效果、对方抽卡后跟抽效果组以及魔法无效化效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 把自己场上1只7星以下的战士族·魔法师族怪兽解放的场合才能从手卡特殊召唤。这个方法的这张卡名的特殊召唤1回合只能有1次。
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
	-- 监听对方抽卡事件并记录该次抽卡数量，以供②效果在连锁结束后判断可抽数量。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_DRAW)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(prop)
	e4:SetOperation(s.regop)
	c:RegisterEffect(e4)
	-- 监听连锁发动事件，用于划分同一连锁组内的抽卡记录时点窗口。
	local e4b=Effect.CreateEffect(c)
	e4b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4b:SetCode(EVENT_CHAINING)
	e4b:SetRange(LOCATION_MZONE)
	e4b:SetProperty(prop)
	e4b:SetOperation(s.chainop)
	c:RegisterEffect(e4b)
	-- 监听连锁全部结束事件，更新当前可发动②效果的抽卡记录可见窗口并清理过期记录。
	local e4c=Effect.CreateEffect(c)
	e4c:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4c:SetCode(EVENT_CHAIN_END)
	e4c:SetRange(LOCATION_MZONE)
	e4c:SetProperty(prop)
	e4c:SetOperation(s.cendop)
	c:RegisterEffect(e4c)
	-- ②：1回合最多2次，对方抽卡的场合才能发动。自己抽出那个数量的卡。
	local e4d=Effect.CreateEffect(c)
	e4d:SetDescription(aux.Stringid(id,0))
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
	e5:SetCategory(CATEGORY_DISABLE)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_CHAIN_SOLVING)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCondition(s.discon)
	e5:SetOperation(s.disop)
	c:RegisterEffect(e5)
end
-- 特召解放素材过滤函数，筛选7星以下的战士族或魔法师族怪兽，且解放后自己怪兽区仍有空位
function s.spfilter(c,tp)
	return c:IsRace(RACE_WARRIOR+RACE_SPELLCASTER) and c:IsLevelBelow(7)
		-- 检查解放该怪兽后自己怪兽区有空位，且该怪兽为自己控制或表侧表示
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续条件函数，检查是否存在可用于解放召唤的怪兽
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检测玩家tp场上是否存在至少1只满足条件的可作为特殊召唤解放的怪兽
	return Duel.CheckReleaseGroupEx(tp,s.spfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续目标选择函数，让玩家选择1只满足条件的怪兽用于解放
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取可用于特殊召唤解放的怪兽组并按s.spfilter筛选
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(s.spfilter,nil,tp)
	-- 提示玩家tp选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续处理函数，将被选中的怪兽作为特殊召唤手续解放
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local tc=e:GetLabelObject()
	-- 将选中的怪兽tc以特殊召唤手续的原因解放
	Duel.Release(tc,REASON_SPSUMMON)
end
-- ①效果抗破坏数值判定函数，使这张卡对战斗或效果破坏具有1回合1次的抗性
function s.indct(e,re,r,rp)
	return bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0
end
-- 计算对方单次抽卡事件对应的抽卡数量（对方效果抽卡时取ev，否则计为1）
function s.drawcount(tp,ev,r,rp)
	if r==REASON_EFFECT and rp==1-tp and ev>0 then
		return ev
	end
	return 1
end
-- 开启或推进抽卡记录的时点窗口era，非连锁中立即令visible同步，连锁中则通过标志位保证同连锁只推进一次
function s.openwin()
	-- 判断当前是否不在连锁处理中（例如通常抽卡或连锁外抽卡）
	if Duel.GetCurrentChain()==0 then
		s.era=s.era+1
		s.visible=s.era
	-- 判断当前连锁中是否尚未推进过era窗口计数
	elseif Duel.GetFlagEffect(0,id)==0 then
		-- 注册直到当前连锁结束重置的全局标识，避免同一连锁内重复递增era
		Duel.RegisterFlagEffect(0,id,RESET_CHAIN,0,1)
		s.era=s.era+1
	end
end
-- 按卡片的FieldID将本次记录的抽卡数量n和当前era存入表s.rec中
function s.addrec(c,n)
	local fid=c:GetFieldID()
	local t=s.rec[fid]
	if not t then
		t={}
		s.rec[fid]=t
	end
	t[#t+1]={n=n,era=s.era}
end
-- EVENT_DRAW连续记录处理函数，去重同一事件组eg后记录对方抽卡的数量
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	if s.seen~=eg then
		s.seen=eg
		s.openwin()
	end
	if ep==tp then return end
	s.addrec(e:GetHandler(),s.drawcount(tp,ev,r,rp))
end
-- EVENT_CHAINING连续处理函数，在连锁1发动时推进era窗口计数以区分新旧连锁组
function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	if ev~=1 then return end
	-- 若本连锁内已经推进过era窗口则直接返回
	if Duel.GetFlagEffect(0,id)~=0 then return end
	-- 注册持续到连锁结束的全局标识效果
	Duel.RegisterFlagEffect(0,id,RESET_CHAIN,0,1)
	s.era=s.era+1
end
-- EVENT_CHAIN_END连续处理函数，将visible更新为最新era并清除s.rec中非当前窗口的旧记录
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
-- 获取当前卡片在visible窗口内且玩家tp能够合法抽取的抽卡数量列表
function s.available(c)
	local t=s.rec[c:GetFieldID()]
	local list={}
	if not t then return list end
	local tp=c:GetControler()
	for i=1,#t do
		local n=t[i].n
		-- 筛选属于当前可见窗口且玩家tp满足抽卡n张条件的记录
		if t[i].era==s.visible and Duel.IsPlayerCanDraw(tp,n) then
			list[#list+1]=n
		end
	end
	return list
end
-- 对可选抽卡数量列表进行去重，生成供玩家宣言的数字选项列表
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
-- 从s.rec中移除当前窗口下已被选定结算的一条数量为n的抽卡记录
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
-- ②效果发动条件函数，判断执行抽卡的玩家是否是对方
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- ②效果目标设置函数，检查可用抽卡记录、若有多种数量选项则让玩家宣言数量，并设置目标玩家与抽卡数
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler() or e:GetOwner()
	local list=s.available(c)
	if chk==0 then return #list>0 end
	local opts=s.distinct(list)
	local n=opts[1]
	if #opts>1 then
		-- 提示玩家tp选择要宣言的抽卡数量
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))
		-- 让玩家tp从可选的抽卡数量列表opts中宣言一个数字
		n=Duel.AnnounceNumber(tp,table.unpack(opts))
	else
		-- 向对方提示本次效果将抽取的卡片数量n
		Duel.Hint(HINT_NUMBER,1-tp,n)
	end
	s.remove_one(c,n)
	-- 将当前连锁的目标玩家设为自己(tp)
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的目标参数设为抽卡数量n
	Duel.SetTargetParam(n)
	-- 登记自己将抽n张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,n)
end
-- ②效果处理函数，读取目标玩家与抽卡数量并执行抽卡
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁设定的目标玩家p和目标抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽取d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
-- ③效果适用条件函数，判断解决中的连锁是否为对方发动的魔法卡且自己手卡在6张以上
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查效果发动者为对方、发动类型为魔法且自己手卡数量达到6张或更多
	return rp==1-tp and re:IsActiveType(TYPE_SPELL) and Duel.GetMatchingGroupCount(aux.TRUE,tp,LOCATION_HAND,0,nil)>=6
end
-- ③效果处理函数，播放卡图提示并将正在解决的对方魔法卡效果无效
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 播放这张卡的卡图提示动画，表明永续无效效果正在适用
	Duel.Hint(HINT_CARD,0,id)
	-- 使当前正在处理（连锁序号ev）的效果无效化
	Duel.NegateEffect(ev)
end
