--蕾禍繚乱狂咲
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：场上的昆虫族·植物族·爬虫类族怪兽的攻击力·守备力上升300，那以外的场上的怪兽的攻击力·守备力下降300。
-- ②：可以从以下效果选择1个发动。
-- ●从卡组把1只「蕾祸」怪兽加入手卡。那之后，选自己1张手卡丢弃。
-- ●自己的手卡·墓地·除外状态的1只「蕾祸」怪兽守备表示特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册永续魔法发动（e1）、场攻/守增减永续效果（e2/e3）及②起动效果（e4）。（缺陷：第26行将 e4 的 SetDescription 误写给了已注册的 e3，见 id 4）
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：场上的昆虫族·植物族·爬虫类族怪兽的攻击力·守备力上升300，那以外的场上的怪兽的攻击力·守备力下降300。（攻击力部分）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetValue(s.val)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	-- ②：可以从以下效果选择1个发动。●从卡组把1只「蕾祸」怪兽加入手卡。那之后，选自己1张手卡丢弃。●自己的手卡·墓地·除外状态的1只「蕾祸」怪兽守备表示特殊召唤。（多处真实缺陷：第26行误写 e3:SetDescription 见 id 4；第65行 OperationInfo 漏 LOCATION_REMOVED 见 id 17；第83行 SpecialSummon 误传 nocheck=true 见 id 29）
	local e4=Effect.CreateEffect(c)
	-- [真实缺陷 YGO324] 第26行对已完成注册的 e3（EFFECT_UPDATE_DEFENSE 永续效果）调用了 SetDescription(aux.Stringid(id,1))，疑似复制粘贴漏改变量名。实际应为正在配置的 e4（②起动效果）设置描述文本，当前写法导致 e4 缺少效果描述而 e3 被无意义修改。
	e3:SetDescription(aux.Stringid(id,1))  --"发动效果"
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,id)
	e4:SetTarget(s.thtg)
	e4:SetOperation(s.thop)
	c:RegisterEffect(e4)
end
-- 效果①的数值计算函数：检查怪兽种族是否含有昆虫族、植物族或爬虫类族，满足则返回+300，否则返回-300。
function s.val(e,c)
	local r=c:GetRace()
	if bit.band(r,RACE_INSECT+RACE_PLANT+RACE_REPTILE)~=0 then return 300
	else return -300 end
end
-- 检索分支过滤函数（filter1）：筛选字段为「蕾祸」（0x1ab）、怪兽卡且可以加入手卡的卡片。
function s.filter1(c)
	return c:IsSetCard(0x1ab) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 特召分支过滤函数（spfilter）：筛选表侧表示或位于非里侧除外/非场上位置（IsFaceupEx）、字段为「蕾祸」（0x1ab）且可守备表示特殊召唤（nocheck=false, nolimit=false）的怪兽。
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsSetCard(0x1ab) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果的目标/分支选择函数：判定检索（b1）与特召（b2）是否满足发动条件，让玩家选择分支并动态设置分类与操作信息。（缺陷：第65行操作信息漏掉 LOCATION_REMOVED；另注第60/62行 CATEGORY_HANDES_SELF 为仓库 constant.lua 定义的合法常量 0x80）
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 检查卡组中是否存在至少1张满足 filter1 的可检索「蕾祸」怪兽。
	local b1=Duel.IsExistingMatchingCard(s.filter1,tp,LOCATION_DECK,0,1,nil)
	-- 检查自己怪兽区（LOCATION_MZONE）可用空位数是否大于0。
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡、墓地及除外区是否存在至少1只满足 spfilter 的可特召「蕾祸」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 两分支皆可用时，弹出选项让 tp 在“检索「蕾祸」怪兽”与“特殊召唤「蕾祸」怪兽”之间二选一。
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))  --"检索「蕾祸」怪兽/特殊召唤「蕾祸」怪兽"
	elseif b1 then
		-- 仅检索分支可用时，向 tp 确认选择“检索「蕾祸」怪兽”。
		op=Duel.SelectOption(tp,aux.Stringid(id,2))  --"检索「蕾祸」怪兽"
	else
		-- 仅特召分支可用时，向 tp 确认选择“特殊召唤「蕾祸」怪兽”，并将返回值+1以对应 op=1。
		op=Duel.SelectOption(tp,aux.Stringid(id,3))+1  --"特殊召唤「蕾祸」怪兽"
	end
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_HANDES_SELF)
		-- 登记从 tp 卡组将1张卡加入手卡（CATEGORY_TOHAND）的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
		-- 登记由 tp 丢弃1张自己手卡（CATEGORY_HANDES_SELF，仓库 constant.lua 中为合法常量 0x80）的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 登记特殊召唤操作信息。[额外真实缺陷] 位置参数仅写了 LOCATION_HAND+LOCATION_GRAVE，漏掉了 LOCATION_REMOVED；与卡文“手卡·墓地·除外状态”及第48、81行实际检索范围不一致，应补全为 LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
	end
end
-- ②效果的处理函数：按 e:GetLabel() 分支执行卡组检索后丢弃1张手卡，或从手卡·墓地·除外区守备表示特殊召唤1只「蕾祸」怪兽。（缺陷：第83行 SpecialSummon 误传 nocheck=true，见 id 29）
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then
		-- 向 tp 发送选择提示信息：“请选择要加入手牌的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让 tp 从卡组选择1只满足 filter1 的「蕾祸」怪兽。
		local g=Duel.SelectMatchingCard(tp,s.filter1,tp,LOCATION_DECK,0,1,1,nil)
		-- 将所选卡片以效果原因加入手卡，并确认操作成功且该卡确实位于手卡。
		if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)~=0 and g:GetFirst():IsLocation(LOCATION_HAND) then
			-- 向对方玩家确认加入手卡的检索卡片。
			Duel.ConfirmCards(1-tp,g)
			-- 手动洗切 tp 的手卡。
			Duel.ShuffleHand(tp)
			-- 调用 Duel.BreakEffect() 使“那之后，选自己1张手卡丢弃”与检索视为不同时处理。
			Duel.BreakEffect()
			-- 让 tp 以效果及丢弃原因（REASON_EFFECT+REASON_DISCARD）选择并丢弃1张手卡。
			Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT+REASON_DISCARD,nil)
		end
	else
		-- 处理特召分支前再次确认 tp 的怪兽区仍有至少1个空位。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 向 tp 发送选择提示信息：“请选择要特殊召唤的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 经 aux.NecroValleyFilter 包装后，让 tp 从手卡、墓地或除外区选择1只满足 spfilter 的「蕾祸」怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 执行守备表示特殊召唤。[额外真实缺陷] 第5个参数 nocheck 误传为 true（无视召唤条件），既违背卡文（并未写“无视召唤条件”），也与第43行 spfilter 中的 IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)（nocheck=false）前后不一致；应改为 false。
			Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP_DEFENSE)
		end
	end
end
