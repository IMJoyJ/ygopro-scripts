--神芸学都アルトメギア
-- 效果：
-- ①：自己在通常召唤外加上只有1次，自己主要阶段可以把1只「无垢者 米底乌斯」召唤。
-- ②：从手卡丢弃1张魔法·陷阱卡，宣言1个同名怪兽不在自己场上存在的「神艺」怪兽的卡名才能发动（这个回合，不能为这个卡名的这个效果发动而宣言相同卡名）。宣言的1只怪兽从卡组加入手卡。这个回合，自己不是「神艺」怪兽以及「无垢者 米底乌斯」不能特殊召唤（除从额外卡组的特殊召唤外）。
-- [特别提示] 卡密映射历史特别提示：2025年4月日版 DUAD-JP 首印将《神艺学都》(DUAD-JP054)与《无垢预幻视》(DUAD-JP055)左下角8位密码印反（首印：74733322=神艺学都，48739627=无垢预幻视）。
-- [特别提示] 2026年10月日版复刻 26WP-JP204《无垢预幻视》时官方将卡面密码勘误为 74733322，欧美资料站（Yugipedia/YGOPRODeck/Master Duel Meta）随之改用 48739627=神艺学都、74733322=无垢预幻视；但全球 YGOPro/MyCard/MDPro3/百鸽/EdoPro 模拟器为兼容既有 .ydk 卡组与 .yrp 录像，目前仍沿用首印映射（本脚本 c74733322.lua = 神艺学都）。将来可能改回也可能因迁移成本长期维持现状，查资料或跨库引用卡号时请务必核对。
local s,id,o=GetID()
-- 初始化卡片效果：登记「无垢者 米底乌斯」卡名记载，并注册场地魔法发动效果、①效果额外通常召唤及②效果起动检索（注：本文件卡密 74733322 沿用 YGOPro/EdoPro 首印映射，详见顶部特别提示）
function s.initial_effect(c)
	-- 登记本卡文本中记载了「无垢者 米底乌斯」(97556336)的卡名
	aux.AddCodeList(c,97556336)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己在通常召唤外加上只有1次，自己主要阶段可以把1只「无垢者 米底乌斯」召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"使用「神艺学都 神艺学园」的效果召唤"
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
	e2:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	-- 限定①效果的额外通常召唤对象为「无垢者 米底乌斯」(97556336)
	e2:SetTarget(aux.TargetBoolFunction(Card.IsCode,97556336))
	c:RegisterEffect(e2)
	-- ②：从手卡丢弃1张魔法·陷阱卡，宣言1个同名怪兽不在自己场上存在的「神艺」怪兽的卡名才能发动（这个回合，不能为这个卡名的这个效果发动而宣言相同卡名）。宣言的1只怪兽从卡组加入手卡。这个回合，自己不是「神艺」怪兽以及「无垢者 米底乌斯」不能特殊召唤（除从额外卡组的特殊召唤外）。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_ANNOUNCE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetCost(s.thcost)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
-- 代价过滤条件：手卡中可以丢弃的魔法·陷阱卡
function s.costfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsDiscardable()
end
-- ②效果的发动代价：检查手卡是否存在可丢弃的魔法·陷阱卡，并丢弃1张作为代价
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张可丢弃的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让发动者从手卡选择并丢弃1张魔法·陷阱卡作为发动代价
	Duel.DiscardHand(tp,s.costfilter,1,1,REASON_COST+REASON_DISCARD,nil)
end
-- 宣言候选过滤条件：可加入手卡的「神艺」怪兽，且自己场上表侧不存在其同名怪兽、本回合未被本卡②效果宣言过
function s.anfilter(c,tp)
	return c:IsSetCard(0x1cd) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
		-- 检查自己场上表侧表示不存在与该卡同名的怪兽
		and not Duel.IsExistingMatchingCard(s.anexfilter,tp,LOCATION_MZONE,0,1,nil,c:GetCode())
		and not c:IsHasEffect(id,tp)
end
-- 辅助过滤条件：表侧表示且卡名为指定卡号的怪兽
function s.anexfilter(c,code)
	return c:IsFaceup() and c:IsCode(code)
end
-- 处理阶段检索过滤条件：卡组中与宣言卡名相同且可加入手卡的「神艺」怪兽
function s.thfilter(c,code)
	return c:IsSetCard(0x1cd) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
		and c:IsCode(code)
end
-- ②效果的发动准备：检查卡组是否存在合法可宣言的「神艺」怪兽，动态构造宣言过滤表并让玩家宣言1个卡名，同时注册本回合禁止重复宣言该卡名的记录效果
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1只满足宣言条件的「神艺」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.anfilter,tp,LOCATION_DECK,0,1,nil,tp) end
	-- 获取自己卡组中所有满足宣言条件的「神艺」怪兽卡片组
	local g=Duel.GetMatchingGroup(s.anfilter,tp,LOCATION_DECK,0,nil,tp)
	local ag=Group.CreateGroup()
	local codes={}
	-- 遍历卡组中的合法候选怪兽，去重收集全部可供宣言的卡号列表
	for c in aux.Next(g) do
		local code=c:GetCode()
		if not ag:IsExists(Card.IsCode,1,nil,code) then
			ag:AddCard(c)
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
	local ncodes={}
	-- 获取自己场上所有表侧表示的「神艺」怪兽，用于排除场上已有卡名
	local exg=Duel.GetMatchingGroup(aux.AND(Card.IsFaceup,Card.IsSetCard),tp,LOCATION_MZONE,0,nil,0x1cd)
	-- 遍历场上表侧表示的「神艺」怪兽，去重收集需排除的卡号列表
	for c in aux.Next(exg) do
		local code=c:GetCode()
		if not ag:IsExists(Card.IsCode,1,nil,code) then
			ag:AddCard(c)
			table.insert(ncodes,code)
		end
	end
	-- 提示发动者宣言一个符合条件的卡名
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)  --"请宣言一个卡名"
	-- 按动态构造的合法卡号过滤表让发动者宣言1个「神艺」怪兽卡名
	local ac=Duel.AnnounceCard(tp,table.unpack(afilter))
	local af={
		TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK,OPCODE_ISTYPE,OPCODE_NOT,
		0x1cd,OPCODE_ISSETCARD,OPCODE_AND,
		TYPE_MONSTER,OPCODE_ISTYPE,OPCODE_AND
	}
	for i=1,#ncodes do
		table.insert(af,ncodes[i])
		table.insert(af,OPCODE_ISCODE)
		table.insert(af,OPCODE_NOT)
		table.insert(af,OPCODE_AND)
	end
	getmetatable(e:GetHandler()).announce_filter=af
	-- 将本次宣言的卡号保存为当前连锁的目标参数，供效果处理阶段检索使用
	Duel.SetTargetParam(ac)
	-- 登记本次连锁的宣言卡名操作信息
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
	-- 登记本次连锁从卡组将1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- （这个回合，不能为这个卡名的这个效果发动而宣言相同卡名）
	local e0=Effect.CreateEffect(e:GetHandler())
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(id)
	e0:SetTargetRange(1,0)
	e0:SetTarget(s.thlimit)
	e0:SetLabel(ac)
	e0:SetReset(RESET_PHASE+PHASE_END)
	-- 向发动者注册记录本回合已宣言卡名的全局效果（通过 code=id 与 s.anfilter 中的 IsHasEffect(id,tp) 配合防重复宣言）
	Duel.RegisterEffect(e0,tp)
end
-- 已宣言卡名记录效果的目标判定：匹配本次已宣言的卡名
function s.thlimit(e,c,tp,re)
	return c:IsCode(e:GetLabel())
end
-- ②效果处理函数：按宣言的卡名从卡组检索1只对应「神艺」怪兽加入手卡并给对方确认，随后施加本回合非额外卡组特殊召唤自肃
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 读取发动时保存的宣言卡号参数
	local ac=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	-- 提示发动者选择要从卡组加入手卡的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只与宣言卡名相同且可加入手卡的「神艺」怪兽
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,ac)
	if g:GetCount()>0 then
		-- 将所选的「神艺」怪兽加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认加入手卡的怪兽
		Duel.ConfirmCards(1-tp,g)
	end
	-- 这个回合，自己不是「神艺」怪兽以及「无垢者 米底乌斯」不能特殊召唤（除从额外卡组的特殊召唤外）。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向发动者注册持续至本回合结束的特殊召唤限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制判定：禁止从额外卡组以外的位置特殊召唤「神艺」怪兽及「无垢者 米底乌斯」(97556336)以外的怪兽
function s.splimit(e,c)
	return not (c:IsSetCard(0x1cd) or c:IsCode(97556336)) and not c:IsLocation(LOCATION_EXTRA)
end
