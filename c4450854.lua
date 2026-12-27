--隠されし機殻
-- 效果：
-- 「隐藏的机壳」在1回合只能发动1张。
-- ①：从自己的额外卡组把最多3只表侧表示的「机壳」灵摆怪兽加入手卡。
function c4450854.initial_effect(c)
	-- 「隐藏的机壳」在1回合只能发动1张。①：从自己的额外卡组把最多3只表侧表示的「机壳」灵摆怪兽加入手卡。（注：存在YGO402缺陷，e1漏写了e1:SetCategory(CATEGORY_TOHAND)）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,4450854+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c4450854.target)
	e1:SetOperation(c4450854.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示、属于「机壳」字段(0xaa)、类型为灵摆怪兽且可加入手卡的卡
function c4450854.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xaa) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
-- 发动目标函数：检查自己额外卡组是否存在至少1只满足filter条件的表侧「机壳」灵摆怪兽，并设置加入手卡操作信息
function c4450854.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组是否存在至少1只满足filter条件的表侧「机壳」灵摆怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c4450854.filter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置当前连锁的加入手卡操作信息（预计从自己额外卡组加入手卡1张）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：从自己额外卡组选择1~3只表侧表示「机壳」灵摆怪兽加入手卡并给对方确认
function c4450854.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送提示信息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让控制者从自己额外卡组选择1~3只表侧表示的「机壳」灵摆怪兽
	local g=Duel.SelectMatchingCard(tp,c4450854.filter,tp,LOCATION_EXTRA,0,1,3,nil)
	if g:GetCount()>0 then
		-- 【真实缺陷/YGO402】此处以REASON_EFFECT将额外卡组的卡加入手卡，且target内已调用SetOperationInfo(0,CATEGORY_TOHAND,...)，但e1在initial_effect中完全未调用SetCategory(CATEGORY_TOHAND)。这会导致依赖GetCategory()判定回手卡分类的效果无法识别本效果。正确做法应在e1注册时补充e1:SetCategory(CATEGORY_TOHAND)。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡片组g给对方确认观看
		Duel.ConfirmCards(1-tp,g)
	end
end
