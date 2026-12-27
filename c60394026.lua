--ライゼオル・プラグイン
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己的墓地·除外状态的1只超量怪兽或「雷火沸动」怪兽为对象才能发动。那只怪兽特殊召唤。那之后，可以从卡组把1张「雷火沸动」卡作为自己场上1只4阶超量怪兽的超量素材。这个回合，自己不用4阶超量怪兽不能攻击宣言。
local s,id,o=GetID()
-- 注册卡号60394026（雷火沸动机插电）的初始化效果，定义其卡发动效果e1
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己的墓地·除外状态的1只超量怪兽或「雷火沸动」怪兽为对象才能发动。那只怪兽特殊召唤。那之后，可以从卡组把1张「雷火沸动」卡作为自己场上1只4阶超量怪兽的超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义过滤函数spfilter：筛选表侧表示或位于墓地的「雷火沸动」怪兽或超量怪兽，且能被该效果正常特殊召唤
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and (c:IsSetCard(0x1be) or c:IsType(TYPE_XYZ))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义效果e1的target函数，检查发动合法性、选择墓地或除外区的特殊召唤对象并声明操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实防御性疏漏 / YGO304】对象转移校验分支：卡文限定对象为「自己的墓地·除外状态」，同函数Duel.IsExistingTarget也仅检查己方区域，但此处漏写了chkc:IsControler(tp)；虽当前OCG暂无对墓地·除外区转移对象的卡，规范写法应补上chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.spfilter(chkc,e,tp) end
	-- 发动时检查自己主要怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地·除外区是否存在至少1张满足spfilter且可成为对象的怪兽
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向玩家tp发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从自己墓地·除外区选择1只满足spfilter的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 声明当前连锁包含将所选怪兽特殊召唤的CATEGORY_SPECIAL_SUMMON操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义过滤函数xyzfilter：筛选自己场上表侧表示的4阶超量怪兽，且卡组存在可作为超量素材的「雷火沸动」卡
function s.xyzfilter(c,e,tp)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsRank(4)
		-- 确认自己卡组中存在至少1张满足mtfilter的「雷火沸动」卡可作为超量素材
		and Duel.IsExistingMatchingCard(s.mtfilter,tp,LOCATION_DECK,0,1,nil,e)
end
-- 定义过滤函数mtfilter：筛选「雷火沸动」字段、可作为超量素材且不受当前效果e免疫的卡
function s.mtfilter(c,e)
	return c:IsSetCard(0x1be)
		and c:IsCanOverlay() and not (e and c:IsImmuneToEffect(e))
end
-- 定义效果e1的activate函数：特殊召唤对象怪兽后，可选从卡组把1张「雷火沸动」卡垫给自己场上1只4阶超量怪兽作为超量素材
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁取对象的怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 若tc仍与效果相关、不受王家长眠之谷限制且成功表侧表示特殊召唤到自己场上
	if tc:IsRelateToEffect(e) and aux.NecroValleyFilter()(tc) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0
		-- 检查自己场上是否存在符合条件的4阶超量怪兽（且卡组有可垫入的「雷火沸动」卡）
		and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_MZONE,0,1,nil,e,tp)
		-- 询问玩家tp是否执行从卡组追加超量素材的可选处理
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否获取超量素材？"
		-- 中断当前效果处理时点，使后续追加超量素材视为「那之后」的不同时处理
		Duel.BreakEffect()
		-- 让玩家tp从自己怪兽区选择1只满足xyzfilter的4阶超量怪兽
		local g=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
		local xc=g:GetFirst()
		-- 向玩家tp发送选择提示：请选择要作为超量素材的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
		-- 让玩家tp从自己卡组选择1张满足mtfilter的「雷火沸动」卡
		local mg=Duel.SelectMatchingCard(tp,s.mtfilter,tp,LOCATION_DECK,0,1,1,nil,e)
		if mg:GetCount()>0 then
			-- 将选中的卡组「雷火沸动」卡mg作为xc的超量素材叠放
			Duel.Overlay(xc,mg)
		end
	end
	-- 这个回合，自己不用4阶超量怪兽不能攻击宣言。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将禁止非4阶超量怪兽攻击宣言的誓约效果注册给玩家tp，持续至本回合结束阶段
	Duel.RegisterEffect(e1,tp)
end
-- 定义攻击限制的目标函数atktg：返回所有不是4阶超量怪兽的怪兽（即禁止这些怪兽攻击宣言）
function s.atktg(e,c)
	return not (c:IsType(TYPE_XYZ) and c:IsRank(4))
end
