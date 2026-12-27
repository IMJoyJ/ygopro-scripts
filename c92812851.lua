--奇跡の魔導剣士
-- 效果：
-- 包含灵摆怪兽的效果怪兽2只以上
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡连接召唤的场合才能发动。从自己的额外卡组（表侧）把1只灵摆怪兽加入手卡。
-- ②：这张卡的攻击力上升自己场上的灵摆怪兽卡数量×100。
-- ③：自己·对方的主要阶段才能发动。把持有用自己的灵摆区域2张卡的灵摆刻度可以灵摆召唤的等级的1只灵摆怪兽从自己的手卡·墓地守备表示特殊召唤。
local s,id,o=GetID()
-- 注册「奇迹之魔导剑士」的苏生限制、连接召唤手续及①②③三个效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加连接召唤手续：包含灵摆怪兽的效果怪兽2只以上；【脚本缺陷/YGO318】真实缺陷：素材过滤使用了 Card.IsType 而非 Card.IsLinkType；ocgcore 的 card::get_link_type() 在卡片位于 LOCATION_SZONE 时会补回 data.type|TYPE_MONSTER，使用 Card.IsType 会导致可从魔陷区当作连接素材的怪兽因当前类型视为魔陷而无法通过效果怪兽校验，正确写法应改为 aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT)。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),2,99,s.gchk)
	-- ②：这张卡的攻击力上升自己场上的灵摆怪兽卡数量×100。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetValue(s.val)
	c:RegisterEffect(e1)
	-- ①：这张卡连接召唤的场合才能发动。从自己的额外卡组（表侧）把1只灵摆怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ③：自己·对方的主要阶段才能发动。把持有用自己的灵摆区域2张卡的灵摆刻度可以灵摆召唤的等级的1只灵摆怪兽从自己的手卡·墓地守备表示特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- 定义连接素材组校验函数：要求素材组中至少包含1只灵摆怪兽
function s.gchk(g)
	-- 【脚本缺陷/YGO318】真实缺陷：素材组校验使用了通用谓词 Card.IsType 而非连接素材专用接口 Card.IsLinkType；ocgcore 中 card::get_link_type() 会在卡片位于魔法与陷阱区域（LOCATION_SZONE）时补回 data.type|TYPE_MONSTER，而 Card.IsType 仅按 get_type() 判断，会导致从魔陷区/灵摆区作为连接素材的灵摆怪兽被漏判为非灵摆，正确写法应改为 return g:IsExists(Card.IsLinkType,1,nil,TYPE_PENDULUM)。
	return g:IsExists(Card.IsType,1,nil,TYPE_PENDULUM)
end
-- 定义②效果的计数过滤函数：判断卡片是否为表侧表示且原始类型包含灵摆的卡（涵盖怪兽区与灵摆区）
function s.afilter(c)
	return c:IsFaceup() and c:GetOriginalType()&TYPE_PENDULUM~=0
end
-- 定义②效果的攻击力增益值函数：返回自己场上满足条件的灵摆怪兽卡数量×100
function s.val(e,c)
	-- 统计自己场上（怪兽区+魔陷区）表侧表示的灵摆怪兽卡数量并乘以100
	return Duel.GetMatchingGroupCount(s.afilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,nil)*100
end
-- 定义①效果的发动条件：判断本卡是否是以连接召唤方式特殊召唤成功的
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 定义①效果的检索过滤函数：判断额外卡组的卡是否为表侧表示灵摆怪兽且可加入手卡
function s.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
-- 定义①效果的对象与操作信息：检查额外卡组是否存在满足条件的表侧灵摆怪兽并登记回手信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组中是否存在至少1只表侧表示且可加入手卡的灵摆怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 登记从自己额外卡组将1张卡加入手卡（CATEGORY_TOHAND）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_EXTRA)
end
-- 定义①效果的处理：从自己额外卡组表侧灵摆怪兽中选择1只加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向操作玩家 tp 发送选择要加入手卡的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己额外卡组选择1只满足条件的表侧灵摆怪兽
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_EXTRA,0,1,1,nil)
	if #g>0 then
		-- 将选中的灵摆怪兽以效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将从额外卡组加入手卡的卡向对方玩家确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义③效果的发动条件：判断当前阶段是否为主要阶段1或主要阶段2
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗阶段
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
-- 定义③效果的特召过滤函数：读取自己两边灵摆区域的当前灵摆刻度，筛选等级严格介于两者之间且能守备表示特召的灵摆怪兽
function s.sfilter(c,e,tp)
	-- 获取自己灵摆区域左右两张卡（序号 0 与 1）
	local l,r=Duel.GetFieldCard(tp,LOCATION_PZONE,0),Duel.GetFieldCard(tp,LOCATION_PZONE,1)
	if not (l and r) then return false end
	local ls,rs,lv=l:GetCurrentScale(),r:GetCurrentScale(),c:GetLevel()
	return c:IsType(TYPE_PENDULUM) and (lv>ls and lv<rs or lv>rs and lv<ls)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 定义③效果的对象与操作信息：检查怪兽区有空位且手卡或墓地存在可特召的符合刻度条件的灵摆怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡或墓地中是否存在满足灵摆刻度等级与守备特召条件的灵摆怪兽
		and Duel.IsExistingMatchingCard(s.sfilter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记从自己手卡或墓地特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_HAND)
end
-- 定义③效果的处理：确认空位后从自己手卡或墓地选择1只符合条件的灵摆怪兽守备表示特殊召唤（墓地部分受王家长眠之谷限制）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己怪兽区域是否有空位，若无则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向操作玩家 tp 发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡或墓地选择1只满足条件且不受王家长眠之谷影响（aux.NecroValleyFilter）的灵摆怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.sfilter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,nil,e,tp)
	-- 将选中的灵摆怪兽以表侧守备表示特殊召唤到自己怪兽区域
	Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
end
