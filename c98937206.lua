--ヴァレット・デトネイター
-- 效果：
-- 这个卡名的①的方法的特殊召唤1回合只能有1次，②的效果1回合只能使用1次。
-- ①：自己场上有龙族·暗属性连接怪兽存在的场合，这张卡可以从手卡特殊召唤。
-- ②：以自己的魔法与陷阱区域1张龙族·暗属性怪兽卡为对象才能发动。那张卡特殊召唤。这个效果特殊召唤的怪兽不能攻击，效果无效化。这个效果的发动后，直到回合结束时自己不是暗属性怪兽不能从额外卡组特殊召唤。
local s,id,o=GetID()
-- 注册卡片的两个效果：e1为手卡特殊召唤规则，e2为从自己魔法与陷阱区域特召龙族·暗属性怪兽卡的起动效果
function s.initial_effect(c)
	-- ①：自己场上有龙族·暗属性连接怪兽存在的场合，这张卡可以从手卡特殊召唤。（卡文共通前提：这个卡名的①的方法的特殊召唤1回合只能有1次，②的效果1回合只能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	c:RegisterEffect(e1)
	-- ②：以自己的魔法与陷阱区域1张龙族·暗属性怪兽卡为对象才能发动。那张卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.spstg)
	e2:SetOperation(s.spsop)
	c:RegisterEffect(e2)
end
-- 定义①效果的场卡条件过滤函数，要求为自己场上表侧表示的龙族·暗属性连接怪兽
function s.cfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_LINK) and c:IsFaceup()
end
-- 定义①效果特殊召唤手续的成立条件检查函数
function s.spcon(e,c)
	if c==nil then return true end
	-- 检查自己场上是否至少有1个可用的主要怪兽区格子
	return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
		-- 检查自己怪兽区是否存在至少1只满足cfilter条件的龙族·暗属性连接怪兽
		and Duel.IsExistingMatchingCard(s.cfilter,c:GetControler(),LOCATION_MZONE,0,1,nil)
end
-- 定义②效果的对象过滤函数，要求c原本是暗属性·龙族怪兽、在场上表侧表示且位于常规魔陷区（序号<5），并能被特殊召唤
function s.sfilter(c,e,tp)
	return (c:GetOriginalType()&TYPE_MONSTER)~=0
		and (c:GetOriginalAttribute()&ATTRIBUTE_DARK)~=0
		and (c:GetOriginalRace()&RACE_DRAGON)~=0
		and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and c:GetSequence()<5
end
-- ②效果的目标判定函数：处理对象转移校验、发动合法性检查并选取自己魔陷区的目标卡
function s.spstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真实缺陷/YGO304] 对象转移校验 `if chkc then` 仅写了 `chkc:IsOnField()`，既缺少控制者限定 `chkc:IsControler(tp)`，也未限定位置 `LOCATION_SZONE`（与卡文及同函数第46/48行的 `tp, LOCATION_SZONE, 0` 矛盾）。受到暗迁士等转移对象效果影响时，可能将对象非法转移到对方场上或自己怪兽区的卡（怪兽区序号同样满足 `GetSequence()<5`）。正确写法应为 `if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and s.sfilter(chkc,e,tp) end`。
	if chkc then return chkc:IsOnField() and s.sfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个可用的空格用于特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己魔法与陷阱区域是否存在至少1张满足sfilter且可成为效果对象的怪兽卡
		and Duel.IsExistingTarget(s.sfilter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 向己方玩家发送选择提示信息：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己魔法与陷阱区域选择1张满足sfilter条件的卡作为效果对象
	local g=Duel.SelectTarget(tp,s.sfilter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	-- 声明当前连锁将要执行该对象卡的特殊召唤操作
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理函数：将对象怪兽卡特殊召唤并施加效果无效与不能攻击，最后为自己施加暗属性额外卡组特召自肃
function s.spsop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡tc
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡仍与当前连锁关联，并使用SpecialSummonStep将其表侧表示特殊召唤到自己场上
	if tc:IsRelateToChain() and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的怪兽效果无效化（注册EFFECT_DISABLE）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这个效果特殊召唤的怪兽效果无效化（注册EFFECT_DISABLE_EFFECT，盖放时重置）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 这个效果特殊召唤的怪兽不能攻击（注册EFFECT_CANNOT_ATTACK）
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_CANNOT_ATTACK)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3)
	end
	-- 结束分步特殊召唤流程，完成特殊召唤并处理相关时点与事件
	Duel.SpecialSummonComplete()
	-- 这个效果的发动后，直到回合结束时自己不是暗属性怪兽不能从额外卡组特殊召唤。
	local e4=Effect.CreateEffect(e:GetHandler())
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetTargetRange(1,0)
	e4:SetTarget(s.splimit)
	e4:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册直到回合结束时的暗属性额外卡组特殊召唤自肃效果
	Duel.RegisterEffect(e4,tp)
end
-- 定义自肃过滤条件：禁止从额外卡组特殊召唤暗属性以外的怪兽
function s.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_DARK) and c:IsLocation(LOCATION_EXTRA)
end
