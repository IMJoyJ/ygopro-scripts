--トリックスター・ライブステージ
-- 效果：
-- 这个卡名的②③的效果1回合各能使用1次，发动的回合，自己不是「淘气仙星」怪兽不能特殊召唤。
-- ①：这张卡的发动时，可以把自己墓地1只「淘气仙星」怪兽加入手卡。
-- ②：自己场上有「淘气仙星」连接怪兽存在的场合才能发动。把1只「淘气仙星衍生物」（天使族·光·1星·攻/守0）特殊召唤。
-- ③：对方的魔法与陷阱区域有卡存在的场合才能发动。把1只「淘气仙星衍生物」特殊召唤。
function c51208046.initial_effect(c)
	-- ①：这张卡的发动时，可以把自己墓地1只「淘气仙星」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c51208046.target)
	e1:SetOperation(c51208046.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上有「淘气仙星」连接怪兽存在的场合才能发动。把1只「淘气仙星衍生物」（天使族·光·1星·攻/守0）特殊召唤。【脚本缺陷 YGO316】e2（及克隆自它的 e3）完全省略了 SetCategory，漏标 CATEGORY_SPECIAL_SUMMON（以及 CATEGORY_TOKEN），导致依赖效果分类判定的卡片效果或 AI 无法识别②③效果包含特殊召唤衍生物。正确思路：在 e2 上补充 e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(51208046,1))  --"特殊召唤衍生物（自己场上有连接怪兽）"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,51208046)
	e2:SetCost(c51208046.cost)
	e2:SetCondition(c51208046.spcon1)
	e2:SetTarget(c51208046.sptg)
	e2:SetOperation(c51208046.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(51208046,2))  --"特殊召唤衍生物（对方魔陷区域有卡）"
	e3:SetCountLimit(1,51208047)
	e3:SetCondition(c51208046.spcon2)
	c:RegisterEffect(e3)
	-- 注册自定义特殊召唤活动计数器，记录本回合是否特殊召唤过非「淘气仙星」怪兽。注：静态分析提示(YGO346) counterfilter 未校验 c:IsFaceup()，按 OCG 裁定里侧特召的怪兽不具有公开字段，不视为「淘气仙星」怪兽，属边缘裁定缺陷，建议补充 c:IsFaceup() 判定。
	Duel.AddCustomActivityCounter(51208046,ACTIVITY_SPSUMMON,c51208046.counterfilter)
end
-- 定义特殊召唤活动计数器过滤函数：检查被特召的怪兽是否属于「淘气仙星」字段。注：未校验 c:IsFaceup()（YGO346），若存在里侧特殊召唤的「淘气仙星」怪兽时会误判为合法特召，建议改为 c:IsFaceup() and c:IsSetCard(0xfb)。
function c51208046.counterfilter(c)
	return c:IsSetCard(0xfb)
end
-- 定义②③效果的发动誓约代价：确认本回合未曾特召过非「淘气仙星」怪兽，并在本回合剩余时间内施加只能特召「淘气仙星」怪兽的限制。
function c51208046.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认本回合自己未曾特殊召唤过「淘气仙星」以外的怪兽。
	if chk==0 then return Duel.GetCustomActivityCount(51208046,tp,ACTIVITY_SPSUMMON)==0 end
	-- 发动的回合，自己不是「淘气仙星」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetLabelObject(e)
	e1:SetTarget(c51208046.splimit)
	-- 将本回合只能特殊召唤「淘气仙星」怪兽的誓约限制效果注册到己方玩家。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制条件：阻止特殊召唤所有非「淘气仙星」字段的怪兽。
function c51208046.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0xfb)
end
-- 过滤自己墓地中可加入手卡的「淘气仙星」怪兽。
function c51208046.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0xfb) and c:IsAbleToHand()
end
-- 场地魔法发动时的目标检查与信息设置：允许无墓地对象时也发动，并登记从墓地加入手卡的操作信息。
function c51208046.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎登记本效果可能从自己墓地将1只怪兽加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- 定义场地魔法发动时的处理：若自己墓地存在符合条件的「淘气仙星」怪兽，则询问玩家是否选1只加入手卡。
function c51208046.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己墓地中所有可加入手卡的「淘气仙星」怪兽卡片组。
	local g=Duel.GetMatchingGroup(c51208046.thfilter,tp,LOCATION_GRAVE,0,nil)
	-- 若墓地存在可回收的怪兽，则询问己方玩家是否选择1只加入手卡。
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(51208046,0)) then  --"是否从墓地把1只「淘气仙星」怪兽加入手卡？"
		-- 向己方玩家发送选择要加入手牌的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选中的「淘气仙星」怪兽以效果原因加入手卡。
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
end
-- 过滤自己场上表侧表示的「淘气仙星」连接怪兽。
function c51208046.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(0xfb) and c:IsType(TYPE_LINK)
end
-- ②效果的发动条件检查：确认自己怪兽区存在至少1只表侧表示的「淘气仙星」连接怪兽。
function c51208046.spcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否有表侧表示的「淘气仙星」连接怪兽。
	return Duel.IsExistingMatchingCard(c51208046.cfilter1,tp,LOCATION_MZONE,0,1,nil)
end
-- 过滤魔法与陷阱区域（序号小于5，不含场地区）的卡。
function c51208046.cfilter2(c)
	return c:GetSequence()<5
end
-- ③效果的发动条件检查：确认对方的魔法与陷阱区域存在至少1张卡。
function c51208046.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方魔法与陷阱区域（序号小于5）是否存在卡。
	return Duel.IsExistingMatchingCard(c51208046.cfilter2,tp,0,LOCATION_SZONE,1,nil)
end
-- ②③效果共用的发动条件检查：确认自己怪兽区有空位，且能够特殊召唤「淘气仙星衍生物」。
function c51208046.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方玩家是否可以特殊召唤「淘气仙星衍生物」（天使族·光·1星·攻/守0）。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,51208047,0xfb,TYPES_TOKEN_MONSTER,0,0,1,RACE_FAIRY,ATTRIBUTE_LIGHT) end
	-- 向对方玩家提示己方选择发动了哪个效果描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 向引擎登记本效果包含特殊召唤衍生物的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 向引擎登记本效果包含特殊召唤的操作信息。【脚本缺陷 YGO316】此处在顶层无条件声明了 CATEGORY_SPECIAL_SUMMON，但对应的效果 e2（及克隆自它的 e3）完全省略了 SetCategory，漏标了 CATEGORY_SPECIAL_SUMMON（及 CATEGORY_TOKEN）。实际影响：依赖 SetCategory 识别特殊召唤或衍生物效果的卡效或 AI 无法正确判定②③效果。正确思路：在 e2 中补上 e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 定义②③效果共用的处理：再次检查怪兽区空位、场地魔法是否与效果保持联系以及能否特召衍生物，若任一不满足则中止。
function c51208046.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否仍有空位，以及这张场地魔法卡是否仍与效果保持联系。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not e:GetHandler():IsRelateToEffect(e)
		-- 再次确认己方玩家仍能够特殊召唤「淘气仙星衍生物」。
		or not Duel.IsPlayerCanSpecialSummonMonster(tp,51208047,0xfb,TYPES_TOKEN_MONSTER,0,0,1,RACE_FAIRY,ATTRIBUTE_LIGHT) then return end
	-- 为己方玩家创建1只「淘气仙星衍生物」。
	local token=Duel.CreateToken(tp,51208047)
	-- 将创建的「淘气仙星衍生物」表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
end
