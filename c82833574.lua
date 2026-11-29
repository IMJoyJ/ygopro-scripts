--神幻学都アルス＝マグナ
local s,id,o=GetID()
-- 初始化卡片效果：注册场地魔法的发动效果（e1）、保护己方「米底乌斯」怪兽效果不被无效的永续效果（e2），以及宣言并从额外卡组特殊召唤「无垢大艺术」连接怪兽的起动效果（e3）。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在场地区域存在，自己的「米底乌斯」怪兽发动的效果不会被无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_DISEFFECT)
	e2:SetRange(LOCATION_FZONE)
	e2:SetValue(s.effectfilter)
	c:RegisterEffect(e2)
	-- ②：自己墓地有「狱神」怪兽存在的场合，从自己墓地把1只融合·同调·超量怪兽除外，宣言1只原本卡名这个回合未被自己的这张卡的效果宣言过的自己额外卡组的「无垢大艺术」连接怪兽的卡名才能发动。从额外卡组把1只宣言的怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_ANNOUNCE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- 抗无效效果的过滤函数：判断编号ct的连锁效果是否由己方发动且来源为「米底乌斯」怪兽。
function s.effectfilter(e,ct)
	local p=e:GetHandler():GetControler()
	-- 获取编号为ct的连锁的效果对象与发动玩家。
	local te,tp=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
	return p==tp and te:GetHandler():IsSetCard(0x1e8) and te:IsActiveType(TYPE_MONSTER)
end
-- 发动条件过滤函数：筛选属于「狱神」字段的怪兽卡。
function s.cfilter(c)
	return c:IsSetCard(0x1ce) and c:IsType(TYPE_MONSTER)
end
-- 效果②的发动条件函数：检查己方墓地是否存在至少1只「狱神」怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断玩家tp的墓地中是否存在满足s.cfilter条件的「狱神」怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil)
end
-- 代价过滤函数：筛选融合、同调或超量怪兽且可以作为代价除外。
function s.cfilter2(c)
	return c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ) and c:IsAbleToRemoveAsCost()
end
-- 效果②的发动代价函数：从己方墓地选择1只融合·同调·超量怪兽以表侧表示除外。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查：确认玩家tp的墓地中存在至少1只满足s.cfilter2条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_GRAVE,0,1,nil) end
	-- 发送选择提示消息，提示玩家tp选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从墓地中选出1只融合·同调·超量怪兽。
	local g=Duel.SelectMatchingCard(tp,s.cfilter2,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的怪兽以表侧表示除外作为发动代价（REASON_COST）。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 特召过滤函数：筛选额外卡组中满足「无垢大艺术」字段、连接怪兽、可特召、额外格位充足且匹配指定卡号的怪兽。
function s.spfilter(c,e,tp,code)
	return c:IsSetCard(0x1e6) and c:IsType(TYPE_LINK)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查将额外卡组怪兽c特殊召唤至玩家tp场上时，额外怪兽区或连接端是否有可用空位。
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
		and (code==0 or c:IsCode(code))
end
-- 宣言候选过滤函数：筛选符合特召条件且本回合尚未被本卡效果标记（宣言过）的怪兽。
function s.anfilter(c,e,tp)
	return s.spfilter(c,e,tp,0) and not c:IsHasEffect(id,tp)
end
-- 效果②的目标函数：收集额外卡组可特召的「无垢大艺术」连接怪兽卡号，让玩家宣言其中1个卡名并登记本回合同名卡宣言限制。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 目标检查：确认玩家tp的额外卡组中存在至少1只满足s.anfilter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.anfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 获取玩家tp额外卡组中所有满足s.anfilter条件的怪兽卡片组。
	local g=Duel.GetMatchingGroup(s.anfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	local ag=Group.CreateGroup()
	local codes={}
	-- 遍历额外卡组候选怪兽组g，收集不重复的卡片代码存入列表codes。
	for tc in aux.Next(g) do
		local code=tc:GetCode()
		if not ag:IsExists(Card.IsCode,1,nil,code) then
			ag:AddCard(tc)
			table.insert(codes,code)
		end
	end
	table.sort(codes)
	local afilter={codes[1],OPCODE_ISCODE}
	if #codes>1 then
		for i=2,#codes do
			table.insert(afilter,codes[i])
			table.insert(afilter,OPCODE_ISCODE)
			table.insert(afilter,OPCODE_OR)
		end
	end
	ag:Clear()
	-- 发送选择提示消息，提示玩家tp宣言一个卡名。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)  --"请宣言一个卡名"
	-- 弹出卡名宣言界面，限制玩家tp只能从合法的afilter卡号列表中宣言1个卡名ac。
	local ac=Duel.AnnounceCard(tp,table.unpack(afilter))
	local af={
		TYPE_LINK,OPCODE_ISTYPE,OPCODE_AND,
		0x1e6,OPCODE_ISSETCARD,OPCODE_AND,
		TYPE_MONSTER,OPCODE_ISTYPE,OPCODE_AND
	}
	getmetatable(e:GetHandler()).announce_filter=af
	-- 将玩家宣言的卡名ac设为当前连锁的目标参数。
	Duel.SetTargetParam(ac)
	-- 向引擎声明本次连锁包含宣言卡名的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
	-- 向引擎声明本次连锁将从tp的额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 宣言过的卡名在这个回合不能再用这张卡的效果宣言。
	local e0=Effect.CreateEffect(e:GetHandler())
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(id)
	e0:SetTargetRange(0xff,0)
	e0:SetTarget(s.anlimit)
	e0:SetLabel(ac)
	e0:SetReset(RESET_PHASE+PHASE_END)
	-- 向决斗引擎注册该回合内限制重复宣言同名卡的字段效果e0。
	Duel.RegisterEffect(e0,tp)
end
-- 重复宣言限制的目标函数：匹配卡号等于已宣言卡名Label的卡片。
function s.anlimit(e,c,tp,re)
	return c:IsCode(e:GetLabel())
end
-- 效果②的处理函数：从额外卡组选择1只与宣言卡名相同的「无垢大艺术」连接怪兽特殊召唤，并赋予其不能作为连接素材的限制。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中读取玩家先前宣言的目标卡号ac。
	local ac=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	-- 发送选择提示消息，提示玩家tp选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从额外卡组中选择1只卡号为ac且满足s.spfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,ac)
	-- 确认选中卡片并将该怪兽以表侧表示特殊召唤到玩家tp场上，判断是否特召成功。
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的怪兽不能作为连接素材。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,1))
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		g:GetFirst():RegisterEffect(e1)
	end
end
